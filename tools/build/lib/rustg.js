import crypto from 'crypto';
import { spawnSync } from 'child_process';
import fs from 'fs';
import Juke from '../juke/index.js';

/** The 32-bit Windows library that BYOND loads as `rust_g` (see code/__DEFINES/rust_g.dm). */
export const RUST_G_DLL = 'rust_g.dll';

const DEPENDENCIES_FILE = 'dependencies.sh';
const RELEASE_BASE_URL = 'https://github.com/tgstation/rust-g/releases/download';
const MAX_DLL_BYTES = 64 * 1024 * 1024;
const DOWNLOAD_TIMEOUT_MS = 120 * 1000;

/** Reads `export NAME=value` from dependencies.sh without executing it. */
const readDependency = (name) => {
  const contents = fs.readFileSync(DEPENDENCIES_FILE, 'utf8');
  const match = contents.match(new RegExp(`^export ${name}=(.*)$`, 'm'));
  if (!match) {
    throw new Error(`${DEPENDENCIES_FILE} does not export ${name}`);
  }
  return match[1].trim().replace(/^(['"])(.*)\1$/, '$2');
};

/** The pinned release and checksum of the DLL that the build installs. */
export const getRustGDllPin = () => {
  const version = readDependency('RUST_G_VERSION');
  const sha256 = readDependency('RUST_G_DLL_SHA256').toLowerCase();
  // Keep the version from escaping the release URL, so a malformed pin cannot
  // fetch from another host or path.
  if (!/^[0-9A-Za-z][0-9A-Za-z._-]*$/.test(version) || version.includes('..')) {
    throw new Error(`Refusing unexpected rust-g version '${version}' in ${DEPENDENCIES_FILE}`);
  }
  if (!/^[0-9a-f]{64}$/.test(sha256)) {
    throw new Error(`RUST_G_DLL_SHA256 in ${DEPENDENCIES_FILE} is not a SHA-256 hash`);
  }
  return {
    version,
    sha256,
    url: `${RELEASE_BASE_URL}/${version}/${RUST_G_DLL}`,
  };
};

const sha256 = (data) => crypto.createHash('sha256').update(data).digest('hex');

/** True when a non-empty DLL already occupies the install path. */
const hasInstalledDll = () => {
  try {
    return fs.statSync(RUST_G_DLL).size > 0;
  } catch {
    return false;
  }
};

/** Downloads the release asset and returns its bytes, refusing an oversized response. */
const download = async (url) => {
  const response = await fetch(url, {
    headers: { 'user-agent': 'tgstation-build' },
    redirect: 'follow',
    signal: AbortSignal.timeout(DOWNLOAD_TIMEOUT_MS),
  });
  if (!response.ok) {
    throw new Error(`HTTP ${response.status} ${response.statusText}`);
  }
  const declaredSize = Number(response.headers.get('content-length'));
  if (Number.isFinite(declaredSize) && declaredSize > MAX_DLL_BYTES) {
    throw new Error(`release asset is larger than ${MAX_DLL_BYTES} bytes`);
  }
  const data = Buffer.from(await response.arrayBuffer());
  if (data.length === 0) {
    throw new Error('release asset is empty');
  }
  if (data.length > MAX_DLL_BYTES) {
    throw new Error(`release asset is larger than ${MAX_DLL_BYTES} bytes`);
  }
  return data;
};

/**
 * Downloads the pinned rust_g.dll from the official rust-g release on Windows.
 * The file is written next to the .dme only after its SHA-256 matches the pin:
 * a failed or tampered download never replaces a working DLL.
 */
export const installRustGDll = async () => {
  const temporary = `${RUST_G_DLL}.${process.pid}.download`;
  let url;
  try {
    if (process.env.BLUEMOON_BUILD_RUST_G === '1') {
      Juke.logger.info('Building patched rust-g from the pinned upstream source');
      const result = spawnSync('powershell.exe', [
        '-NoProfile',
        '-ExecutionPolicy', 'Bypass',
        '-File', 'tools/ci/build_rust_g.ps1',
        '-OutputPath', RUST_G_DLL,
      ], { stdio: 'inherit', shell: false });
      if (result.error) {
        throw result.error;
      }
      if (result.status !== 0) {
        throw new Error(`patched rust-g build exited with code ${result.status}`);
      }
      return;
    }
    const pin = getRustGDllPin();
    url = pin.url;
    Juke.logger.info(`Downloading rust-g ${pin.version} ${RUST_G_DLL}`);
    const data = await download(pin.url);
    const actualSha256 = sha256(data);
    if (actualSha256 !== pin.sha256) {
      throw new Error(
        `SHA-256 mismatch: expected ${pin.sha256}, got ${actualSha256}`
      );
    }
    fs.writeFileSync(temporary, data);
    if (hasInstalledDll()) {
      // A working copy is already there (another build won the race, or the
      // caller uses a custom build); never overwrite it.
      Juke.logger.info(`${RUST_G_DLL} already exists, keeping it`);
      return;
    }
    try {
      fs.rmSync(RUST_G_DLL, { force: true });
      fs.renameSync(temporary, RUST_G_DLL);
    } catch (error) {
      // Another build may have installed the same verified file first.
      if (!hasInstalledDll()) {
        throw error;
      }
    }
    Juke.logger.info(`Installed verified ${RUST_G_DLL} (rust-g ${pin.version})`);
  } catch (error) {
    Juke.logger.error(`Could not install ${RUST_G_DLL}: ${error.message}`);
    if (url) {
      Juke.logger.error(`Download ${url} manually and place it in the repository root,`);
    }
    Juke.logger.error('or set CBT_SKIP_RUST_G_DOWNLOAD=1 to build without it.');
    throw new Juke.ExitCode(1);
  } finally {
    fs.rmSync(temporary, { force: true });
  }
};

/** True when a build on this machine needs the Windows DLL and it is absent or empty. */
export const needsRustGDll = () => {
  if (process.platform !== 'win32' || process.env.CBT_SKIP_RUST_G_DOWNLOAD === '1') {
    return false;
  }
  if (!hasInstalledDll()) {
    return true;
  }
  // The file is already there, so it is never overwritten. Still point out a
  // stale or custom build after a rust-g bump; hash comparison is cheap.
  try {
    const pin = getRustGDllPin();
    if (sha256(fs.readFileSync(RUST_G_DLL)) !== pin.sha256) {
      Juke.logger.warn(
        `${RUST_G_DLL} does not match the pinned rust-g ${pin.version}; keeping the existing file. `
        + `Delete it to download the verified release, or set CBT_SKIP_RUST_G_DOWNLOAD=1 to silence this.`
      );
    }
  } catch {
    // A broken pin is reported when a download is actually needed.
  }
  return false;
};

/** Installs the pinned Windows DLL once, before the first build that needs it. */
export const RustGDllTarget = new Juke.Target({
  name: 'rust-g-dll',
  onlyWhen: needsRustGDll,
  executes: installRustGDll,
});
