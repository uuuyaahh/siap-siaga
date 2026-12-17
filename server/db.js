import { Pool } from '@neondatabase/serverless';
import seedIncidents from '../api/data/incidents.json' with { type: 'json' };

const INCIDENT_LOCK_ID = 7312026;
let schemaPromise;

function getPool() {
  if (!process.env.DATABASE_URL) {
    const error = new Error('DATABASE_URL is not configured.');
    error.statusCode = 503;
    throw error;
  }

  if (!globalThis.siagaDatabasePool) {
    globalThis.siagaDatabasePool = new Pool({
      connectionString: process.env.DATABASE_URL,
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
  await ensureSchema();
  const result = await getPool().query(
    `SELECT payload FROM incidents
     ORDER BY (payload->>'timestamp') DESC, created_at DESC`,
  );
  return result.rows.map((row) => row.payload);
}

export async function getIncident(id) {
  await ensureSchema();
  const result = await getPool().query('SELECT payload FROM incidents WHERE id = $1', [id]);
  return result.rows[0]?.payload ?? null;
}

export async function withIncidentTransaction(callback) {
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

export async function findIncidents(client, category) {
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
  return withIncidentTransaction(async (client) => {
    await client.query('DELETE FROM incidents');
    await saveIncidentBatch(client, incidents);
  });
}
