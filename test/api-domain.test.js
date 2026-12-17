import assert from 'node:assert/strict';
import test from 'node:test';
import {
  categoryLabel,
  createPdpToken,
  findNearestResponder,
  haversineMeters,
  parseBoolean,
} from '../server/domain.js';

test('haversine distance returns meters for one degree of longitude at the equator', () => {
  assert.ok(Math.abs(haversineMeters(0, 0, 0, 1) - 111195) < 20);
});

test('nearest responder considers the incident category', () => {
  assert.equal(findNearestResponder(5.18, 97.14, 'accident').agency, 'medical');
  assert.equal(findNearestResponder(5.1785, 97.144, 'fire').agency, 'fire');
});

test('boolean parsing handles Flutter multipart values', () => {
  assert.equal(parseBoolean('true'), true);
  assert.equal(parseBoolean('false'), false);
  assert.equal(parseBoolean(undefined, true), true);
});

test('anonymous tokens are opaque and category labels remain available', () => {
  assert.match(createPdpToken('incident'), /^PDP-SHA256-[A-F0-9]{10}$/);
  assert.equal(categoryLabel('accident'), 'Kecelakaan Lalu Lintas');
});
