import { randomUUID } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { Pool } from '@neondatabase/serverless';
import { del, list, put } from '@vercel/blob';

const seedIncidents = JSON.parse(
  readFileSync(new URL('../api/data/incidents.json', import.meta.url), 'utf8'),
);

const INCIDENT_LOCK_ID = 7312026;
const BLOB_INCIDENTS_PREFIX = 'data/incidents';
const BLOB_SNAPSHOT_PREFIX = 'data/incidents-v3-';
const BLOB_LEGACY_PATH = 'data/incidents.json';
let schemaPromise;

function hasPostgres() {
  return Boolean(process.env.DATABASE_URL || process.env.POSTGRES_URL);
}

function hasBlob() {
  return Boolean(process.env.BLOB_READ_WRITE_TOKEN || process.env.BLOB_STORE_ID);
}

function requireStorageMode() {
  if (hasPostgres()) return 'postgres';
  if (hasBlob()) return 'blob';
  const error = new Error('Storage belum dikonfigurasi (DATABASE_URL atau Vercel Blob diperlukan).');
  error.statusCode = 503;
  throw error;
}

function sortByTimestampDesc(items) {
  return [...items].sort((a, b) => String(b.timestamp ?? '').localeCompare(String(a.timestamp ?? '')));
}

async function writeBlobIncidents(incidents) {
  const pathname = `${BLOB_SNAPSHOT_PREFIX}${String(Date.now()).padStart(15, '0')}-${randomUUID().slice(0, 8)}.json`;
  const created = await put(pathname, JSON.stringify(incidents), {
    access: 'public',
    addRandomSuffix: false,
    contentType: 'application/json',
    cacheControlMaxAge: 60,
  });

  try {
    const { blobs } = await list({ prefix: BLOB_INCIDENTS_PREFIX });
    const snapshots = blobs
      .filter((b) => b.pathname.startsWith(BLOB_SNAPSHOT_PREFIX) && b.pathname.endsWith('.json'))
      .sort((a, b) => b.pathname.localeCompare(a.pathname));
    const oldSnapshots = blobs.filter(
      (b) =>
        b.pathname.startsWith('data/incidents-') &&
        !b.pathname.startsWith(BLOB_SNAPSHOT_PREFIX) &&
        b.pathname.endsWith('.json'),
    );
    const legacy = blobs.filter((b) => b.pathname === BLOB_LEGACY_PATH);
    const urlsToDelete = [
      ...snapshots.slice(2).map((b) => b.url),
      ...oldSnapshots.map((b) => b.url),
      ...legacy.map((b) => b.url),
    ];
    if (urlsToDelete.length > 0) {
      await del(urlsToDelete);
    }
  } catch (error) {
    console.warn('Blob snapshot cleanup warning:', error?.message ?? error);
  }

  return created;
}

async function readBlobIncidents() {
  const { blobs } = await list({ prefix: BLOB_INCIDENTS_PREFIX });
  const snapshots = blobs
    .filter((b) => b.pathname.startsWith(BLOB_SNAPSHOT_PREFIX) && b.pathname.endsWith('.json'))
    .sort((a, b) => b.pathname.localeCompare(a.pathname));
  const latest = snapshots[0];

  if (!latest) {
    const initial = structuredClone(seedIncidents);
    await writeBlobIncidents(initial);
    return initial;
  }

  const res = await fetch(latest.url, { cache: 'no-store' });
  if (!res.ok) {
    throw new Error(`Failed to fetch latest incidents snapshot (${res.status}).`);
  }
  const data = await res.json();
  return Array.isArray(data) ? data : structuredClone(seedIncidents);
}

function getPool() {
  const connectionString = process.env.DATABASE_URL || process.env.POSTGRES_URL;
  if (!connectionString) {
    const error = new Error('DATABASE_URL is not configured.');
    error.statusCode = 503;
    throw error;
  }

  if (!globalThis.siagaDatabasePool) {
    globalThis.siagaDatabasePool = new Pool({
      connectionString,
      max: 1,
    });
  }
  return globalThis.siagaDatabasePool;
}

async function ensureSchema() {
  if (!schemaPromise) {
    schemaPromise = (async () => {
      const pool = getPool();
      await pool.query(`
        CREATE TABLE IF NOT EXISTS incidents (
          id TEXT PRIMARY KEY,
          payload JSONB NOT NULL,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
          updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        )
      `);

      await pool.query(`
        CREATE TABLE IF NOT EXISTS incident_media (
          id TEXT PRIMARY KEY,
          mime_type TEXT NOT NULL,
          data BYTEA NOT NULL,
          created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
        )
      `);

      const result = await pool.query('SELECT COUNT(*)::int AS count FROM incidents');
      if (result.rows[0].count === 0) {
        for (const incident of seedIncidents) {
          await pool.query(
            `INSERT INTO incidents (id, payload, created_at, updated_at)
             VALUES ($1, $2::jsonb, COALESCE($3::timestamptz, NOW()), NOW())
             ON CONFLICT (id) DO NOTHING`,
            [incident.id, JSON.stringify(incident), incident.createdTimestamp ?? incident.timestamp],
          );
        }
      }
    })().catch((error) => {
      schemaPromise = undefined;
      throw error;
    });
  }

  await schemaPromise;
}

export async function listIncidents() {
  if (requireStorageMode() === 'blob') {
    return sortByTimestampDesc(await readBlobIncidents());
  }
  await ensureSchema();
  const result = await getPool().query(
    `SELECT payload FROM incidents
     ORDER BY (payload->>'timestamp') DESC, created_at DESC`,
  );
  return result.rows.map((row) => row.payload);
}

export async function getIncident(id) {
  if (requireStorageMode() === 'blob') {
    const incidents = await readBlobIncidents();
    return incidents.find((item) => item.id === id) ?? null;
  }
  await ensureSchema();
  const result = await getPool().query('SELECT payload FROM incidents WHERE id = $1', [id]);
  return result.rows[0]?.payload ?? null;
}

export async function withIncidentTransaction(callback) {
  if (requireStorageMode() === 'blob') {
    const incidents = await readBlobIncidents();
    const client = { mode: 'blob', incidents, dirty: false };
    const result = await callback(client);
    if (client.dirty) {
      await writeBlobIncidents(client.incidents);
    }
    return result;
  }

  await ensureSchema();
  const client = await getPool().connect();

  try {
    await client.query('BEGIN');
    await client.query('SELECT pg_advisory_xact_lock($1)', [INCIDENT_LOCK_ID]);
    const result = await callback(client);
    await client.query('COMMIT');
    return result;
  } catch (error) {
    await client.query('ROLLBACK');
    throw error;
  } finally {
    client.release();
  }
}

export async function getIncidentForUpdate(client, id) {
  if (client?.mode === 'blob') {
    return client.incidents.find((item) => item.id === id) ?? null;
  }
  const result = await client.query('SELECT payload FROM incidents WHERE id = $1 FOR UPDATE', [id]);
  return result.rows[0]?.payload ?? null;
}

export async function incidentExists(client, id) {
  if (client?.mode === 'blob') {
    return client.incidents.some((item) => item.id === id);
  }
  const found = await client.query('SELECT 1 FROM incidents WHERE id = $1', [id]);
  return found.rowCount > 0;
}

export async function findIncidents(client, category) {
  if (client?.mode === 'blob') {
    return sortByTimestampDesc(
      client.incidents.filter(
        (item) =>
          item.category === category &&
          !['resolved', 'rejected'].includes(item.status || 'pending'),
      ),
    );
  }
  const result = await client.query(
    `SELECT payload FROM incidents
     WHERE payload->>'category' = $1
       AND COALESCE(payload->>'status', 'pending') NOT IN ('resolved', 'rejected')
     ORDER BY (payload->>'timestamp') DESC`,
    [category],
  );
  return result.rows.map((row) => row.payload);
}

export async function saveIncident(client, incident) {
  if (client?.mode === 'blob') {
    const index = client.incidents.findIndex((item) => item.id === incident.id);
    if (index >= 0) {
      client.incidents[index] = incident;
    } else {
      client.incidents.unshift(incident);
    }
    client.dirty = true;
    return;
  }
  await client.query(
    `INSERT INTO incidents (id, payload, created_at, updated_at)
     VALUES ($1, $2::jsonb, COALESCE($3::timestamptz, NOW()), NOW())
     ON CONFLICT (id) DO UPDATE SET
       payload = EXCLUDED.payload,
       updated_at = NOW()`,
    [incident.id, JSON.stringify(incident), incident.createdTimestamp ?? incident.timestamp],
  );
}

export async function saveIncidentBatch(client, incidents) {
  for (const incident of incidents) {
    await saveIncident(client, incident);
  }
}

export async function replaceIncidents(incidents) {
  if (requireStorageMode() === 'blob') {
    await writeBlobIncidents(incidents);
    return;
  }
  return withIncidentTransaction(async (client) => {
    await client.query('DELETE FROM incidents');
    await saveIncidentBatch(client, incidents);
  });
}

export async function saveMediaRecord(id, mimeType, buffer) {
  await ensureSchema();
  await getPool().query(
    `INSERT INTO incident_media (id, mime_type, data)
     VALUES ($1, $2, $3)
     ON CONFLICT (id) DO UPDATE SET
       mime_type = EXCLUDED.mime_type,
       data = EXCLUDED.data`,
    [id, mimeType, buffer],
  );
}

export async function getMediaRecord(id) {
  await ensureSchema();
  const result = await getPool().query(
    'SELECT id, mime_type, data FROM incident_media WHERE id = $1',
    [id],
  );
  const row = result.rows[0];
  if (!row) return null;
  return {
    id: row.id,
    mimeType: row.mime_type,
    data: Buffer.isBuffer(row.data) ? row.data : Buffer.from(row.data),
  };
}
