import assert from 'node:assert/strict';
import test from 'node:test';
import { gcSummary, summarizeGcLogs } from './dm_gc_report.mjs';

test('одиночные и пакетные harddel считаются без двойного учёта', () => {
  const gc = summarizeGcLogs(
    '## GC: -- [0x123] | /mob/living/carbon/human не собрался (warnfail, ~120с, внешних ссылок: 1) --',
    '[time] ## HARD DELETE /mob/living/carbon/human: 25мс, очередь харддела: 2\r\n'
    + '## HARD DELETE сводка (дешевле 10мс): 3 шт на 5мс | /datum/mind x1, /mob/living/carbon/human/protean x2\n'
    + '## GC: отложенный харддел снесён /mob/living/carbon/human: ждал 15с',
  );
  assert.equal(gc.warnfail, 1);
  assert.equal(gc.harddels, 4);
  assert.equal(gc.humanHarddels, 3);
  assert.equal(gc.types['/datum/mind'], 1);
  assert.equal(gc.truncated, false);
});

test('сокращённая сводка сохраняет общий итог и отмечает нижнюю границу human', () => {
  const gc = summarizeGcLogs('', '## HARD DELETE сводка (дешевле 10мс): 38 шт на 0.2мс | /datum/controller/subsystem/democracy x1 (и ещё 37 типов)');
  assert.equal(gc.harddels, 38);
  assert.equal(gc.truncated, true);
  assert.match(gcSummary([{ name: 'shard1', gc }]).join('\n'), /≥ 0/);
});

test('отсутствующие журналы отличаются от пустых', () => {
  assert.deepEqual(gcSummary([{ name: 'missing', gc: summarizeGcLogs(null, null) }]), []);
  const gc = summarizeGcLogs('', '');
  assert.equal(gc.warnfail, 0);
  assert.equal(gc.harddels, 0);
  assert.match(gcSummary([
    { name: 'present', gc },
    { name: 'missing', gc: summarizeGcLogs(null, null) },
  ]).join('\n'), /missing \| нет журнала \| нет журнала/);
});

test('намеренные fixture-harddel остаются видимыми и повторы не теряются', () => {
  const gc = summarizeGcLogs('', '## HARD DELETE /obj/effect/gc_rewrite_test_object: 1мс');
  const summary = gcSummary([{ name: 'shard2-retry', gc }]).join('\n');
  assert.match(summary, /shard2-retry \| 0 \| 1 \| 0/);
  assert.match(summary, /gc_rewrite_test_object/);
});
