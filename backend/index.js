const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');
require('dotenv').config();

const app = express();
const port = process.env.PORT || 3000;

// ── Middleware ──────────────────────────────────────────────────────────────
app.use(cors());
app.use(express.json({ limit: '10mb' })); // support large payloads if needed

// ── PostgreSQL Connection ───────────────────────────────────────────────────
const connectionString = process.env.DATABASE_URL;

if (!connectionString || connectionString.includes('ep-xxxx')) {
  console.warn('[!] WARNING: DATABASE_URL is not configured correctly in .env.');
  console.warn('[!] Please update .env with your actual Neon connection string.');
}

const pool = new Pool({
  connectionString: connectionString,
  ssl: {
    rejectUnauthorized: false // Required for Neon serverless connections
  }
});

// ── Database Schema Migration ────────────────────────────────────────────────
async function initializeDatabase() {
  const queryText = `
    CREATE TABLE IF NOT EXISTS payloads (
      id SERIAL PRIMARY KEY,
      device_id VARCHAR(255) NOT NULL,
      device_name VARCHAR(255),
      received_at TIMESTAMP NOT NULL,
      byte_length INT NOT NULL,
      expected_byte_length INT,
      hardware_acknowledged BOOLEAN,
      payload_base64 TEXT NOT NULL,
      payload_text TEXT, -- Automatically decoded text representation for easy inspection
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `;
  try {
    const client = await pool.connect();
    await client.query(queryText);
    client.release();
    console.log('[✓] Database connection verified. Table "payloads" is ready.');
  } catch (err) {
    console.error('[!] Database initialization failed:', err.message);
  }
}

// Initialize on startup
initializeDatabase();

// ── Routes ──────────────────────────────────────────────────────────────────

// 1. Healthcheck / Home Page
app.get('/', (req, res) => {
  res.json({
    status: 'online',
    service: 'KriSHE MRV Cloud Backend',
    database: connectionString && !connectionString.includes('ep-xxxx') ? 'Connected (Neon)' : 'Not configured'
  });
});

// 2. POST /api/payloads - Upload payload from mobile app
app.post('/api/payloads', async (req, res) => {
  const {
    device_id,
    device_name,
    received_at,
    byte_length,
    expected_byte_length,
    hardware_acknowledged,
    payload_base64
  } = req.body;

  // Validate required fields
  if (!device_id || !received_at || !payload_base64) {
    return res.status(400).json({
      error: 'Missing required fields: device_id, received_at, or payload_base64.'
    });
  }

  // Attempt to decode the base64 payload to plain text for debugging/inspection
  let payloadText = null;
  try {
    const buffer = Buffer.from(payload_base64, 'base64');
    payloadText = buffer.toString('utf-8');
  } catch (err) {
    console.warn('[!] Could not decode payload bytes as UTF-8 text:', err.message);
  }

  const queryText = `
    INSERT INTO payloads (
      device_id, device_name, received_at, byte_length, 
      expected_byte_length, hardware_acknowledged, payload_base64, payload_text
    ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)
    RETURNING id;
  `;

  const values = [
    device_id,
    device_name || null,
    new Date(received_at),
    byte_length || 0,
    expected_byte_length || null,
    hardware_acknowledged || false,
    payload_base64,
    payloadText
  ];

  try {
    const result = await pool.query(queryText, values);
    const newId = result.rows[0].id;
    console.log(`[✓] Saved payload from ${device_name || device_id} to DB (ID: ${newId}).`);
    
    // Log decoded text snippet if readable
    if (payloadText) {
      console.log(`--- Payload Snippet ---\n${payloadText.substring(0, 150)}...\n-----------------------`);
    }

    res.status(201).json({
      message: 'Payload successfully uploaded and saved to Neon cloud.',
      id: newId
    });
  } catch (err) {
    console.error('[!] Failed to insert payload:', err.message);
    res.status(500).json({ error: 'Database write failed.', details: err.message });
  }
});

// 3. GET /api/payloads - Fetch all payloads (for verification)
app.get('/api/payloads', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM payloads ORDER BY received_at DESC;');
    res.json(result.rows);
  } catch (err) {
    console.error('[!] Failed to query payloads:', err.message);
    res.status(500).json({ error: 'Database read failed.', details: err.message });
  }
});

// ── Start Server ────────────────────────────────────────────────────────────
app.listen(port, () => {
  console.log(`\n==================================================`);
  console.log(`[✓] Backend server listening at http://localhost:${port}`);
  console.log(`[✓] Exposing POST /api/payloads and GET /api/payloads`);
  console.log(`==================================================\n`);
});
