import { getDbPool } from './_db.js';

export default async function handler(event, context) {
  const pool = getDbPool();
  const start = Date.now();

  try {
    const result = await pool.query('SELECT NOW() as now');
    const duration = Date.now() - start;

    return {
      statusCode: 200,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        status: 'ok',
        latencyMs: duration,
        dbTime: result.rows[0].now,
        region: process.env.NETLIFY_REGION || 'local'
      })
    };
  } catch (error) {
    return {
      statusCode: 500,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        status: 'error',
        message: error.message,
        code: error.code
      })
    };
  }
}
