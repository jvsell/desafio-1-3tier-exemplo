#!/bin/bash
# Para a API se estiver rodando. Não falha no primeiro deploy (serviço ainda não existe).
if systemctl list-unit-files | grep -q contacts-api.service; then
  systemctl stop contacts-api || true
fi
