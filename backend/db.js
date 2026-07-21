const { Pool } = require('pg');

// Pool de conexões com o PostgreSQL (RDS - Tier 3).
// Todas as credenciais vêm de variáveis de ambiente para não vazar segredo no código.
const pool = new Pool({
  host: process.env.DB_HOST,
  port: process.env.DB_PORT || 5432,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  max: 10,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 5000,
  // RDS exige SSL. rejectUnauthorized false aceita o cert gerenciado da AWS
  // sem precisar embutir o CA bundle (suficiente para ambiente de estudo).
  ssl: process.env.DB_SSL === 'false' ? false : { rejectUnauthorized: false },
});

pool.on('error', (err) => {
  console.error('Erro inesperado no pool do PostgreSQL:', err);
});

module.exports = {
  query: (text, params) => pool.query(text, params),
  pool,
};
