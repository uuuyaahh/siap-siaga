import assert from 'node:assert/strict';
import { Readable } from 'node:stream';
import test from 'node:test';
import incidentsHandler from '../api/incidents.js';
import officerActionsHandler from '../api/officer_actions.js';
import { readRequest } from '../server/http.js';

function createResponse() {
  return {
    headers: {},
    statusCode: 200,
    body: '',
    setHeader(name, value) {
      this.headers[name] = value;
    },
    end(body = '') {
      this.body = body;
    },
  };
}

function createJsonRequest(method, payload, url = '/') {
  const req = Readable.from([Buffer.from(JSON.stringify(payload), 'utf8')]);
  req.method = method;
  req.url = url;
  req.headers = { 'content-type': 'application/json' };
  return req;
}

test('incident endpoint handles CORS preflight without a database connection', async () => {
  const response = createResponse();
  await incidentsHandler({ method: 'OPTIONS', headers: {} }, response);
  assert.equal(response.statusCode, 204);
  assert.equal(response.headers['Access-Control-Allow-Methods'], 'GET, POST, PUT, OPTIONS');
});

test('officer endpoint rejects unsupported HTTP methods', async () => {
  const response = createResponse();
  await officerActionsHandler({ method: 'DELETE', headers: {}, url: '/' }, response);
  assert.equal(response.statusCode, 405);
  assert.equal(JSON.parse(response.body).success, false);
});

test('officer endpoint handles JSON POST officer_login cleanly', async () => {
  const req = createJsonRequest('POST', {
    action: 'officer_login',
    unitCode: 'POS-DK-01',
    officerId: 'NRP-12345',
    password: 'siaga112',
    tacticalRole: 'Komandan Regu',
  });
  const response = createResponse();
  await officerActionsHandler(req, response);
  assert.equal(response.statusCode, 200);
  const json = JSON.parse(response.body);
  assert.equal(json.success, true);
  assert.equal(json.data.unitCode, 'POS-DK-01');
  assert.match(json.data.sessionToken, /^TACTICAL-/);
});

test('incident endpoint validates empty JSON POST fields cleanly', async () => {
  const req = createJsonRequest('POST', { title: '', category: '' });
  const response = createResponse();
  await incidentsHandler(req, response);
  assert.equal(response.statusCode, 400);
  const json = JSON.parse(response.body);
  assert.equal(json.success, false);
});

test('incident endpoint validates JSON PUT status cleanly', async () => {
  const req = createJsonRequest('PUT', { id: 'INC-2026-101', status: 'invalid_status' });
  const response = createResponse();
  await incidentsHandler(req, response);
  assert.equal(response.statusCode, 400);
  const json = JSON.parse(response.body);
  assert.equal(json.message, 'ID insiden atau status tidak valid.');
});

test('readRequest normalizes JSON, urlencoded, and pre-parsed Vercel body shapes', async () => {
  const jsonReq = createJsonRequest('POST', { action: 'ping', count: 2 });
  const jsonResult = await readRequest(jsonReq);
  assert.deepEqual(jsonResult, { fields: { action: 'ping', count: 2 }, file: undefined });

  const formReq = Readable.from([Buffer.from('action=officer_login&unitCode=POS-DK-01', 'utf8')]);
  formReq.headers = { 'content-type': 'application/x-www-form-urlencoded' };
  const formResult = await readRequest(formReq);
  assert.deepEqual(formResult, {
    fields: { action: 'officer_login', unitCode: 'POS-DK-01' },
    file: undefined,
  });

  const preParsedReq = {
    readableEnded: true,
    body: { action: 'preparsed', ok: true },
    headers: { 'content-type': 'application/json' },
  };
  const preParsedResult = await readRequest(preParsedReq);
  assert.deepEqual(preParsedResult, { fields: { action: 'preparsed', ok: true }, file: undefined });
});
