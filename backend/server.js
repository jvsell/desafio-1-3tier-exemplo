require('dotenv').config();
const express = require('express');
const cors = require('cors');
const db = require('./db');

const app = express();
const PORT = process.env.PORT || 3000;

// CORS liberado para o frontend hospedado no S3.
// Em produção, troque "*" pela URL exata do bucket/site.
app.use(cors({ origin: process.env.CORS_ORIGIN || '*' }));
app.use(express.json());

// As rotas ficam num router montado em "/" (acesso direto pelo ALB / target group)
// e em "/api" (acesso via CloudFront, que encaminha /api/* para o ALB).
const router = express.Router();

// Healthcheck - usado pelo target group do ALB e para monitoramento.
router.get('/health', async (_req, res) => {
  try {
    await db.query('SELECT 1');
    res.json({ status: 'ok', db: 'up' });
  } catch (err) {
    res.status(503).json({ status: 'degraded', db: 'down', error: err.message });
  }
});

// Validação simples de payload de contato.
function validateContact(body) {
  const errors = [];
  if (!body.nome || !body.nome.trim()) errors.push('nome é obrigatório');
  if (!body.email || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(body.email)) {
    errors.push('email inválido');
  }
  return errors;
}

// LISTAR
router.get('/contacts', async (_req, res) => {
  try {
    const { rows } = await db.query('SELECT * FROM contacts ORDER BY nome ASC');
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// CRIAR
router.post('/contacts', async (req, res) => {
  const errors = validateContact(req.body);
  if (errors.length) return res.status(400).json({ errors });

  const { nome, email, telefone } = req.body;
  try {
    const { rows } = await db.query(
      'INSERT INTO contacts (nome, email, telefone) VALUES ($1, $2, $3) RETURNING *',
      [nome.trim(), email.trim(), telefone ? telefone.trim() : null]
    );
    res.status(201).json(rows[0]);
  } catch (err) {
    if (err.code === '23505') {
      return res.status(409).json({ error: 'Já existe um contato com esse email' });
    }
    res.status(500).json({ error: err.message });
  }
});

// ATUALIZAR
router.put('/contacts/:id', async (req, res) => {
  const errors = validateContact(req.body);
  if (errors.length) return res.status(400).json({ errors });

  const { id } = req.params;
  const { nome, email, telefone } = req.body;
  try {
    const { rows } = await db.query(
      `UPDATE contacts SET nome = $1, email = $2, telefone = $3
       WHERE id = $4 RETURNING *`,
      [nome.trim(), email.trim(), telefone ? telefone.trim() : null, id]
    );
    if (!rows.length) return res.status(404).json({ error: 'Contato não encontrado' });
    res.json(rows[0]);
  } catch (err) {
    if (err.code === '23505') {
      return res.status(409).json({ error: 'Já existe um contato com esse email' });
    }
    res.status(500).json({ error: err.message });
  }
});

// DELETAR
router.delete('/contacts/:id', async (req, res) => {
  try {
    const { rowCount } = await db.query('DELETE FROM contacts WHERE id = $1', [req.params.id]);
    if (!rowCount) return res.status(404).json({ error: 'Contato não encontrado' });
    res.status(204).send();
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Mesmo conjunto de rotas exposto na raiz e sob /api.
app.use('/', router);
app.use('/api', router);

app.listen(PORT, '0.0.0.0', () => {
  console.log(`API de contatos rodando na porta ${PORT}`);
});
