import * as commonCollections from 'common/collections';
import * as commonFp from 'common/fp';
import * as commonMath from 'common/math';
import * as commonReact from 'common/react';
import * as commonRedux from 'common/redux';
import * as commonStorage from 'common/storage';
import * as commonString from 'common/string';
import * as commonUuid from 'common/uuid';
import * as React from 'react';
import * as ReactJsxDevRuntime from 'react/jsx-dev-runtime';
import * as ReactJsxRuntime from 'react/jsx-runtime';
import * as ReactDom from 'react-dom';
import * as ReactDomClient from 'react-dom/client';

import * as tguiAssets from './assets';
import * as tguiBackend from './backend';
import * as tguiComponents from './components';
import * as tguiConstants from './constants';
import * as tguiFormat from './format';
import * as tguiLayouts from './layouts';
import * as tguiSanitize from './sanitize';

export const setupLazyRuntime = () => {
  window.__TGUI_LAZY_RUNTIME__ = {
    commonCollections,
    commonFp,
    commonMath,
    commonReact,
    commonRedux,
    commonStorage,
    commonString,
    commonUuid,
    react: React,
    reactDom: ReactDom,
    reactDomClient: ReactDomClient,
    jsxRuntime: ReactJsxRuntime,
    jsxDevRuntime: ReactJsxDevRuntime,
    assets: tguiAssets,
    backend: tguiBackend,
    components: tguiComponents,
    constants: tguiConstants,
    format: tguiFormat,
    layouts: tguiLayouts,
    sanitize: tguiSanitize,
  };
};
