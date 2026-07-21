#!/bin/bash
set -euo pipefail

# Confirma que a API respondeu no /health antes de considerar o deploy bem-sucedido.
PORT="$(grep '^PORT=' /opt/app/.env | cut -d= -f2)"
PORT="${PORT:-3000}"

for i in $(seq 1 10); do
  if curl -fsS "http://localhost:$PORT/health" > /dev/null; then
    echo "Healthcheck OK"
    exit 0
  fi
  echo "Aguardando a API subir... ($i/10)"
  sleep 3
done

echo "API não respondeu no /health"
exit 1
