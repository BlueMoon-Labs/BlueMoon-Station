import fs from 'fs';
import path from 'path';
import Juke from '../juke/index.js';
import { regQuery } from './winreg.js';

/**
 * Cached path to DM compiler
 */
let dmPath;

export const getDmPath = async () => {
  if (dmPath) {
    return dmPath;
  }
  dmPath = await (async () => {
    // Search in array of paths
    const paths = [
      ...((process.env.DM_EXE && process.env.DM_EXE.split(',')) || []),
      'C:\\Program Files\\BYOND\\bin\\dm.exe',
      'C:\\Program Files (x86)\\BYOND\\bin\\dm.exe',
      ['reg', 'HKLM\\Software\\Dantom\\BYOND', 'installpath'],
      ['reg', 'HKLM\\SOFTWARE\\WOW6432Node\\Dantom\\BYOND', 'installpath'],
    ];
    const isFile = path => {
      try {
        return fs.statSync(path).isFile();
      }
      catch (err) {
        return false;
      }
    };
    for (let path of paths) {
      // Resolve a registry key
      if (Array.isArray(path)) {
        const [type, ...args] = path;
        path = await regQuery(...args);
      }
      if (!path) {
        continue;
      }
      // Check if path exists
      if (isFile(path)) {
        return path;
      }
      if (isFile(path + '/dm.exe')) {
        return path + '/dm.exe';
      }
      if (isFile(path + '/bin/dm.exe')) {
        return path + '/bin/dm.exe';
      }
    }
    // Default paths
    return (
      process.platform === 'win32' && 'dm.exe'
      || 'DreamMaker'
    );
  })();
  return dmPath;
};

/**
 * @param {string} dmeFile
 * @param {{ defines?: string[], warningsAsErrors?: boolean }} options
 */
export const DreamMaker = async (dmeFile, options = {}) => {
  const dmPath = await getDmPath();
  // Get project basename
  const dmeBaseName = dmeFile.replace(/\.dme$/, '');
  // Make sure output files are writable
  const testOutputFile = (name) => {
    try {
      fs.closeSync(fs.openSync(name, 'r+'));
    }
    catch (err) {
      if (err && err.code === 'ENOENT') {
        return;
      }
      if (err && err.code === 'EBUSY') {
        Juke.logger.error(`File '${name}' is locked by the DreamDaemon process.`);
        Juke.logger.error(`Stop the currently running server and try again.`);
        throw new Juke.ExitCode(1);
      }
      throw err;
    }
  };
  testOutputFile(`${dmeBaseName}.dmb`);
  testOutputFile(`${dmeBaseName}.rsc`);
  // Compile
  const { defines, warningsAsErrors } = options;
  const compile = async (project) => {
    try {
      const { combined } = await Juke.exec(dmPath, [project]);
      // Не публикуем временные DMB и RSC, пока результат не принят целиком.
      if (warningsAsErrors && / - \d+ errors?, [1-9]\d* warnings?/.test(combined)) {
        Juke.logger.error('Compile warnings are treated as errors.');
        throw new Juke.ExitCode(1);
      }
    }
    catch (error) {
      if (error.signal) {
        Juke.logger.error(`DreamMaker (${project}): процесс завершён сигналом ${error.signal}.`);
      }
      throw error;
    }
  };
  if (defines && defines.length > 0) {
    const injectedContent = defines
      .map(x => `#define ${x}\n`)
      .join('');
    fs.writeFileSync(`${dmeBaseName}.m.dme`, injectedContent);
    const dmeContent = fs.readFileSync(`${dmeBaseName}.dme`);
    fs.appendFileSync(`${dmeBaseName}.m.dme`, dmeContent);
    await compile(`${dmeBaseName}.m.dme`);
    fs.renameSync(`${dmeBaseName}.m.dmb`, `${dmeBaseName}.dmb`);
    fs.renameSync(`${dmeBaseName}.m.rsc`, `${dmeBaseName}.rsc`);
    fs.unlinkSync(`${dmeBaseName}.m.dme`);
  }
  else {
    await compile(dmeFile);
  }
};

export const getDreamDaemonPath = async () => {
  const dmPath = await getDmPath();
  const baseDir = path.dirname(dmPath);
  const ddExeName = process.platform === 'win32' ? 'dd.exe' : 'DreamDaemon';
  return baseDir === '.' ? ddExeName : path.join(baseDir, ddExeName);
};

// В Windows используем консольный режим DreamDaemon для вывода журнала запуска.
export const dreamDaemonArguments = (dmbFile, ...args) => [
  dmbFile,
  ...(process.platform === 'win32' ? ['-console'] : []),
  ...args,
];

export const DreamDaemon = async (dmbFile, ...args) => {
  return Juke.exec(await getDreamDaemonPath(), dreamDaemonArguments(dmbFile, ...args), { windowsHide: true });
};
