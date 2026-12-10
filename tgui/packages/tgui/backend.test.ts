import { backendReducer } from './backend';

jest.mock('./drag', () => ({}));
jest.mock('./focus', () => ({}));
jest.mock('./renderer', () => ({}));

describe('backend shared state snapshots', () => {
  test('preserves local values when replacing server state, including matching keys', () => {
    let state = backendReducer(undefined, {
      type: 'backend/setLocalState',
      payload: { key: 'brigTab', nextState: 1 },
    });
    state = backendReducer(state, {
      type: 'backend/update',
      payload: { shared: { brigTab: '2', unused: '0' } },
    });
    expect(state.local).toEqual({ brigTab: 1 });
    expect(state.shared).toEqual({ brigTab: 2, unused: 0 });
    state = backendReducer(state, {
      type: 'backend/update',
      payload: { shared: {} },
    });
    expect(state.local).toEqual({ brigTab: 1 });
    expect(state.shared).toEqual({});
  });

  test('clears local state when suspending a reused window', () => {
    const state = backendReducer(undefined, {
      type: 'backend/setLocalState',
      payload: { key: 'brigTab', nextState: 1 },
    });
    expect(backendReducer(state, {
      type: 'backend/suspendSuccess',
      payload: { timestamp: 1 },
    }).local).toEqual({});
  });

  test('removes evicted keys while applying the new snapshot', () => {
    const initial = backendReducer(undefined, {
      type: 'backend/update',
      payload: { shared: { old: '1', category: '"old"' } },
    });
    const next = backendReducer(initial, {
      type: 'backend/update',
      payload: { shared: { category: '"new"' } },
    });
    expect(next.shared).toEqual({ category: 'new' });
    expect(initial.shared).toEqual({ old: 1, category: 'old' });
  });

  test('preserves shared state in an update without a snapshot', () => {
    const initial = backendReducer(undefined, {
      type: 'backend/update',
      payload: { shared: { category: '2' } },
    });
    const next = backendReducer(initial, {
      type: 'backend/update',
      payload: { data: { updated: true } },
    });
    expect(next.shared).toEqual({ category: 2 });
  });

  test('keeps the empty-string reset and accepts an empty snapshot', () => {
    const reset = backendReducer(undefined, {
      type: 'backend/update',
      payload: { shared: { category: '' } },
    });
    expect(reset.shared).toEqual({ category: undefined });
    expect(backendReducer(reset, {
      type: 'backend/update',
      payload: { shared: {} },
    }).shared).toEqual({});
  });
});
