// Connessione centralizzata a Postgres (Neon) per Netlify Functions.
// Richiede il pacchetto "pg" come dipendenza: npm install pg.
// Configurare le variabili ambiente NEON_DB_URL o PGHOST/PGUSER/PGDATABASE/PGPASSWORD/PGPORT.

import { Pool } from 'pg';

let cachedPool;

export function getDbPool() {
  if (!cachedPool) {
    cachedPool = new Pool({
      connectionString: process.env.NEON_DB_URL,
      ssl: process.env.PGSSL === 'false' ? false : { rejectUnauthorized: false }
    });
  }
  return cachedPool;
}

export async function withClient(callback) {
  const pool = getDbPool();
  const client = await pool.connect();
  try {
    return await callback(client);
  } finally {
    client.release();
  }
}
