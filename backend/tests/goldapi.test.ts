import assert from 'node:assert/strict';
import test from 'node:test';
import { normalizeGoldApiResponse } from '../src/providers/goldapi.ts';

test('normalizes a valid XAU/VND provider quote', () => {
  const collectedAt = new Date('2026-11-28T03:00:00.000Z');
  const quote = normalizeGoldApiResponse({
    metal: 'XAU',
    currency: 'VND',
    price: 146_123_456.7,
    timestamp: 1_763_000_000,
  }, collectedAt);

  assert.equal(quote.productId, 'world-xau-vnd');
  assert.equal(quote.spotPrice, 146_123_457);
  assert.equal(quote.unit, 'troy_ounce');
  assert.equal(quote.collectedAt, collectedAt);
  assert.ok(quote.providerTimestamp instanceof Date);
  assert.equal(quote.sourceUrl, 'https://www.goldapi.io/api/XAU/VND');
});

test('uses an explicit unit and ISO provider timestamp when supplied', () => {
  const quote = normalizeGoldApiResponse({
    metal: 'XAU',
    currency: 'VND',
    price: 100,
    unit: 'gram',
    datetime: '2026-11-28T02:00:00.000Z',
  });

  assert.equal(quote.unit, 'gram');
  assert.equal(quote.providerTimestamp?.toISOString(), '2026-11-28T02:00:00.000Z');
});

test('rejects other metals, currencies, and invalid prices', () => {
  assert.throws(() => normalizeGoldApiResponse({ metal: 'AG', currency: 'VND', price: 10 }), /PROVIDER_INVALID_RESPONSE/);
  assert.throws(() => normalizeGoldApiResponse({ metal: 'XAU', currency: 'USD', price: 10 }), /PROVIDER_INVALID_RESPONSE/);
  assert.throws(() => normalizeGoldApiResponse({ metal: 'XAU', currency: 'VND', price: Number.NaN }), /PROVIDER_INVALID_RESPONSE/);
  assert.throws(() => normalizeGoldApiResponse({ metal: 'XAU', currency: 'VND', price: 0 }), /PROVIDER_INVALID_RESPONSE/);
});
