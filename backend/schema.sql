-- Tier 3 (RDS PostgreSQL) - schema da Lista de Contatos
CREATE TABLE IF NOT EXISTS contacts (
  id         SERIAL PRIMARY KEY,
  nome       VARCHAR(120) NOT NULL,
  email      VARCHAR(180) NOT NULL,
  telefone   VARCHAR(40),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Evita cadastrar o mesmo email duas vezes.
CREATE UNIQUE INDEX IF NOT EXISTS idx_contacts_email ON contacts (lower(email));
