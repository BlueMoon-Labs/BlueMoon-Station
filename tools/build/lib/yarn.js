import Juke from '../juke/index.js';
import { withWindowsBuildTemp } from './build-temp.js';

let yarnPath;

const runYarn = (args, environment) => {
  if (!yarnPath) {
    yarnPath = Juke.glob('./tgui/.yarn/releases/*.cjs')[0]
      .replace('/tgui/', '/');
  }
  return Juke.exec('node', [yarnPath, ...args], {
    cwd: './tgui',
    ...(environment && { env: environment }),
  });
};

export const yarn = (...args) => runYarn(args);

export const yarnWithBuildTemp = (...args) => withWindowsBuildTemp(
  (environment) => runYarn(args, environment),
);
