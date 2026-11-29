import test from 'node:test';
import assert from 'node:assert/strict';
import { trainAndPredict } from '../src/modules/predictions/linearRegression.js';

function syntheticSeedRecords() {
  const records = [];
  const today = new Date('2026-11-27T12:00:00.000Z');

  for (let dayOffset = 60; dayOffset >= 1; dayOffset -= 1) {
    const day = new Date(today);
    day.setUTCDate(day.getUTCDate() - dayOffset);
    const date = day.toISOString().slice(0, 10);
    const weekday = day.getUTCDay();

    for (let hour = 7; hour <= 21; hour += 1) {
      const morning = Math.max(0, 8 - Math.abs(hour - 9) * 2);
      const lunch = Math.max(0, 12 - Math.abs(hour - 14) * 3);
      const evening = Math.max(0, 7 - Math.abs(hour - 18) * 2);
      const weekend = weekday === 0 || weekday === 6 ? 5 : 0;
      const variation = ((dayOffset * 7 + hour * 13) % 7) - 3;

      records.push({
        fecha: date,
        hora: hour,
        personas: Math.max(0, 3 + morning + lunch + evening + weekend + variation)
      });
    }
  }

  return records;
}

test('no inventa una prediccion con menos de 30 periodos', () => {
  const result = trainAndPredict(syntheticSeedRecords().slice(0, 20), {
    fecha: '2026-11-28',
    hora: 14
  });

  assert.deepEqual(result, { ready: false, minimum: 30, available: 20 });
});

test('entrena, valida cronologicamente y devuelve metricas finitas con la semilla', () => {
  const result = trainAndPredict(syntheticSeedRecords(), {
    fecha: '2026-11-28',
    hora: 14
  });

  assert.equal(result.ready, true);
  assert.equal(result.metrics.trainingRecords, 720);
  assert.equal(result.metrics.validationRecords, 180);
  assert.equal(Number.isInteger(result.forecast), true);
  assert.equal(result.forecast >= 0, true);
  assert.equal(Number.isFinite(result.metrics.mae), true);
  assert.equal(Number.isFinite(result.metrics.baselineMae), true);
  assert.equal(result.variables.length, 3);
});

test('ordena los registros por fecha y hora antes de entrenar', () => {
  const rows = syntheticSeedRecords();
  const target = { fecha: '2026-11-28', hora: 14 };
  const ordered = trainAndPredict(rows, target);
  const reversed = trainAndPredict([...rows].reverse(), target);

  assert.equal(reversed.forecast, ordered.forecast);
  assert.deepEqual(reversed.metrics, ordered.metrics);
});
