require('dotenv').config();
const fs = require('fs');
const path = require('path');
const { pool } = require('./db');

// Roda o schema.sql contra o RDS. Idempotente (usa IF NOT EXISTS).
async function migrate() {
  const sql = fs.readFileSync(path.join(__dirname, 'schema.sql'), 'utf8');
  try {
    await pool.query(sql);
    console.log('Migração aplicada com sucesso.');
  } catch (err) {
    console.error('Falha na migração:', err.message);
    process.exit(1);
  } finally {
    await pool.end();
  }
}

migrate();
