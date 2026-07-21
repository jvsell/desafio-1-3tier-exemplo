#!/bin/bash
# Bootstrap mínimo das instâncias do ASG (Tier 2).
# NÃO instala a aplicação — isso é responsabilidade do CodeDeploy.
# Sem 'set -e' para nunca abortar antes de subir os agentes.
exec > >(tee -a /var/log/user-data.log) 2>&1
echo "=== user_data $(date) ==="

# Node.js 20
curl -fsSL https://rpm.nodesource.com/setup_20.x | bash - || true
dnf install -y nodejs ruby wget || true

# Agente SSM: no AL2023 NÃO vem pré-instalado; instala o RPM oficial.
dnf install -y "https://s3.${aws_region}.amazonaws.com/amazon-ssm-${aws_region}/latest/linux_amd64/amazon-ssm-agent.rpm" || true
systemctl enable --now amazon-ssm-agent || true

# Agente CodeDeploy
cd /home/ec2-user
wget -q "https://aws-codedeploy-${aws_region}.s3.${aws_region}.amazonaws.com/latest/install" || true
chmod +x ./install || true
./install auto || true
systemctl enable --now codedeploy-agent || true

echo "=== user_data OK ==="
