#!/bin/bash
set -uo pipefail
# Log tudo para facilitar diagnóstico (aparece em scripts.log do CodeDeploy).
exec > >(tee -a /var/log/contacts-after-install.log) 2>&1
echo "=== after_install $(date) ==="

APP_DIR=/opt/app
PROJECT_NAME="contatos-3tier"

# Região via IMDSv2 (AL2023 exige token).
TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
  -H "X-aws-ec2-metadata-token-ttl-seconds: 300" || true)
REGION=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
  http://169.254.169.254/latest/meta-data/placement/region || echo us-east-1)
echo "region=$REGION"

# Garante AWS CLI (AL2023 normalmente já tem; instala se faltar).
if ! command -v aws >/dev/null 2>&1; then
  echo "AWS CLI ausente, instalando..."
  dnf install -y awscli || dnf install -y aws-cli || true
fi

cd "$APP_DIR"

get_param() {
  aws ssm get-parameter --name "/$PROJECT_NAME/$1" --with-decryption \
    --query 'Parameter.Value' --output text --region "$REGION"
}

DB_HOST="$(get_param DB_HOST)"
DB_NAME="$(get_param DB_NAME)"
DB_USER="$(get_param DB_USER)"
DB_PASSWORD="$(get_param DB_PASSWORD)"
APP_PORT="$(get_param APP_PORT)"

if [ -z "${DB_HOST:-}" ] || [ "$DB_HOST" = "None" ]; then
  echo "ERRO: não consegui ler os parâmetros do SSM"
  exit 1
fi

cat > "$APP_DIR/.env" <<EOF
PORT=$APP_PORT
CORS_ORIGIN=*
DB_HOST=$DB_HOST
DB_PORT=5432
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_NAME=$DB_NAME
DB_SSL=true
EOF

echo "Instalando dependências..."
npm install --omit=dev

# Migração idempotente. Não derruba o deploy se o RDS estiver indisponível.
npm run migrate || echo "AVISO: migração adiada."

# Serviço systemd.
cat > /etc/systemd/system/contacts-api.service <<EOF
[Unit]
Description=Contacts API
After=network.target

[Service]
WorkingDirectory=$APP_DIR
ExecStart=/usr/bin/node server.js
Restart=always
EnvironmentFile=$APP_DIR/.env

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
echo "=== after_install OK ==="
