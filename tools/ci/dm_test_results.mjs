// Статусы из code/modules/unit_tests/_unit_tests.dm. Эти же правила читает отчёт из артефактов.
export const PASSED = 0;
export const FAILED = 1;
export const SKIPPED = 2;
const MAX_RETRIED_TESTS = 10;

// null означает неполный или повреждённый отчёт. Пустой массив — отчёт без отказов.
export const failedTests = (results) => {
  if (!results || typeof results !== 'object' || Array.isArray(results)) return null;
  const entries = Object.entries(results);
  if (!entries.length) return null;
  const failed = [];
  for (const [name, result] of entries) {
    if (!name || ![PASSED, FAILED, SKIPPED].includes(result?.status)) return null;
    if (result.status === FAILED) failed.push(name);
  }
  return failed;
};

export const finished = (info) => info?.exit === 0 && info.timed_out === false && !info.signal;
export const cleanRun = (info, failed) => finished(info) && info.clean === true && failed?.length === 0;

export const canRetry = (info, failed) => finished(info) && info.clean === false
  && failed?.length > 0 && failed.length <= MAX_RETRIED_TESTS;

export const passedRetry = (info, failed, results) => cleanRun(info, failedTests(results))
  && failed.every((name) => results[name]?.status === PASSED);
