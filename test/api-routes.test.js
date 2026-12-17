import assert from 'node:assert/strict';
import test from 'node:test';
import incidentsHandler from '../api/incidents.js';
import officerActionsHandler from '../api/officer_actions.js';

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
