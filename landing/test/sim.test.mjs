import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { computeGroupEqualBalances, formatIndianDigits, formatINR } from '../js/balance-engine.js';

const fixturesPath = path.resolve('landing/test/balance_fixtures.json');
const fixtures = JSON.parse(fs.readFileSync(fixturesPath, 'utf8'));

test('Indian grouping formats rupees accurately', () => {
  assert.equal(formatIndianDigits(1234567), '12,34,567');
  assert.equal(formatINR(123456700), '\u20B912,34,567');
  assert.equal(formatINR(15050), '\u20B9150.50');
});

for (const fx of fixtures) {
  test(`BalanceEngine parity: ${fx.name}`, () => {
    const actual = computeGroupEqualBalances(fx.rows);
    assert.equal(actual.totalPaise, fx.expected.totalPaise);
    assert.deepEqual(actual.netBalances, fx.expected.netBalances);
    assert.deepEqual(actual.debts, fx.expected.debts);
  });
}
