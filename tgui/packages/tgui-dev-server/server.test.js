const http = require('http');
const fs = require('fs');
const os = require('os');
const path = require('path');
const {
  computeAcceptKey,
  encodeTextFrame,
  resolveSafePath,
  createDevServer,
} = require('./server.cjs');

describe('computeAcceptKey', () => {
  // RFC 6455 пример: ключ -> accept
  test('matches RFC 6455 sample vector', () => {
    expect(computeAcceptKey('dGhlIHNhbXBsZSBub25jZQ==')).toBe(
      's3pPLMBiTxaQ9kYGzzhZRbK+xOo=',
    );
  });
});

describe('encodeTextFrame', () => {
  test('short payload uses single-byte length, FIN+text opcode', () => {
    const frame = encodeTextFrame('hi');
    expect(frame[0]).toBe(0x81);
    expect(frame[1]).toBe(2);
    expect(frame.slice(2).toString('utf8')).toBe('hi');
  });

  test('medium payload (>=126) uses 16-bit length', () => {
    const text = 'x'.repeat(200);
    const frame = encodeTextFrame(text);
    expect(frame[0]).toBe(0x81);
    expect(frame[1]).toBe(126);
    expect(frame.readUInt16BE(2)).toBe(200);
    expect(frame.slice(4).toString('utf8')).toBe(text);
  });
});

describe('resolveSafePath', () => {
  const root = path.resolve('/srv/tgui/public');

  test('resolves a normal file inside root', () => {
    expect(resolveSafePath(root, '/tgui.bundle.js')).toBe(
      path.join(root, 'tgui.bundle.js'),
    );
  });

  test('rooted .. stays inside root (cannot climb above the leading slash)', () => {
    const resolved = resolveSafePath(root, '/../../etc/passwd');
    expect(resolved).not.toBeNull();
    expect(resolved.startsWith(root + path.sep)).toBe(true);
  });

  test('rejects relative escape above root', () => {
    expect(resolveSafePath(root, 'a/../../../evil')).toBeNull();
  });

  test('rejects sibling dir sharing a name prefix (public vs public-evil)', () => {
    // Это и есть граница, которую чинит startsWith(root + sep):
    // ".../public-evil" нельзя считать внутри ".../public".
    expect(resolveSafePath(root, '../public-evil/secret')).toBeNull();
  });

  test.each(['/%00.js', '/file.txt:private', '/folder%5csecret', '/%0a.js', '/%zz'])('rejects unsafe filesystem input %s', (url) => {
    expect(resolveSafePath(root, url)).toBeNull();
  });
});

describe('createDevServer static serving', () => {
  let dir;
  let fixture;
  let dev;

  beforeAll((done) => {
    fixture = fs.mkdtempSync(path.join(os.tmpdir(), 'tgui-dev-'));
    dir = path.join(fixture, 'public');
    const outside = path.join(fixture, 'outside');
    fs.mkdirSync(dir);
    fs.mkdirSync(outside);
    fs.writeFileSync(path.join(outside, 'secret.txt'), 'private fixture');
    fs.symlinkSync(outside, path.join(dir, 'escape'), process.platform === 'win32' ? 'junction' : 'dir');
    fs.writeFileSync(path.join(dir, 'tgui.bundle.js'), 'console.log(1)');
    dev = createDevServer({ port: 0, publicDir: dir });
    dev.listen().then(done);
  });

  afterAll((done) => {
    dev.server.close(() => {
      fs.rmSync(fixture, { recursive: true, force: true });
      done();
    });
  });

  test('serves bundle file with CORS and no-store', (done) => {
    const port = dev.server.address().port;
    http.get(`http://127.0.0.1:${port}/tgui.bundle.js`, (res) => {
      let body = '';
      res.on('data', (c) => (body += c));
      res.on('end', () => {
        expect(res.statusCode).toBe(200);
        expect(res.headers['access-control-allow-origin']).toBe('*');
        expect(res.headers['cache-control']).toBe('no-store');
        expect(body).toBe('console.log(1)');
        done();
      });
    });
  });

  test('returns 404 for missing file', (done) => {
    const port = dev.server.address().port;
    http.get(`http://127.0.0.1:${port}/nope.js`, (res) => {
      expect(res.statusCode).toBe(404);
      res.resume();
      done();
    });
  });

  test('does not open a file after the response closes during stat', async () => {
    const realStat = fs.promises.stat.bind(fs.promises);
    let enterStat;
    let releaseStat;
    const entered = new Promise((resolve) => { enterStat = resolve; });
    const gate = new Promise((resolve) => { releaseStat = resolve; });
    const stat = jest.spyOn(fs.promises, 'stat').mockImplementation(async (file) => {
      enterStat();
      await gate;
      return realStat(file);
    });
    const open = jest.spyOn(fs, 'createReadStream');
    const response = new http.ServerResponse({ method: 'GET' });
    const handler = dev.server.listeners('request')[0];
    try {
      const handling = handler({ url: '/tgui.bundle.js' }, response);
      await entered;
      response.destroy();
      releaseStat();
      await handling;
      expect(open).not.toHaveBeenCalled();
    } finally {
      releaseStat();
      stat.mockRestore();
      open.mockRestore();
    }
  });

  test.each(['/%00.js', '/file.txt:private', '/escape/secret.txt'])('rejects unsafe HTTP request %s without exposing a file', (url, done) => {
    const port = dev.server.address().port;
    http.get(`http://127.0.0.1:${port}${url}`, (res) => {
      let body = '';
      res.on('data', (chunk) => (body += chunk));
      res.on('end', () => {
        expect(res.statusCode).toBe(403);
        expect(body).not.toContain('private fixture');
        done();
      });
    }).on('error', done);
  });
});
