const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: {
    rejectUnauthorized: false
  }
});

async function check() {
  try {
    const res = await pool.query('SELECT COUNT(*) FROM payloads;');
    console.log(`Total payloads in DB: ${res.rows[0].count}`);
    
    if (parseInt(res.rows[0].count) > 0) {
      const rows = await pool.query('SELECT id, device_id, device_name, received_at, byte_length, payload_text FROM payloads ORDER BY received_at DESC LIMIT 5;');
      console.log('\n--- Recent Payloads ---');
      console.log(JSON.stringify(rows.rows, null, 2));
    }
  } catch (err) {
    console.error('Error querying DB:', err.message);
  } finally {
    await pool.end();
  }
}

check();
