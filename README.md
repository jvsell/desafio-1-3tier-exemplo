# Desafio 1 — Aplicação 3 Tiers na AWS (Lista de Contatos)

Aplicação de exemplo em **arquitetura de 3 camadas** na AWS, provisionada por **Terraform** e com **CI/CD via GitHub Actions** (autenticação por **OIDC**, sem chaves de acesso).

```
                         ┌──────── Tier 1 (Frontend) ────────┐
   Usuário ──HTTPS──►  CloudFront  ──►  S3 (privado, OAC)
                         └───────────────────────────────────┘

                         ┌──────── Tier 2 (Backend) ─────────┐
   Usuário ──HTTP───►  ALB (público)  ──►  Auto Scaling Group
                                            EC2 (subnet PRIVADA)
                                            deploy via CodeDeploy
                         └───────────────────────────────────┘

                         ┌──────── Tier 3 (Banco) ───────────┐
                                    RDS PostgreSQL (subnet PRIVADA)
                         └───────────────────────────────────┘

   EC2 privadas → internet via NAT Gateway (agentes, pacotes)
```

## Diagrama da arquitetura

O diagrama editável (ícones oficiais AWS) está em [`docs/arquitetura.drawio`](docs/arquitetura.drawio).
Abra em [app.diagrams.net](https://app.diagrams.net) (*Open Existing Diagram*) ou no VS Code com a
extensão *Draw.io Integration*.

## Camadas

| Tier | Serviço AWS | Tecnologia | Segurança |
|------|-------------|-----------|-----------|
| 1 — Frontend | S3 + CloudFront | HTML/CSS/JS | Bucket **privado**, só CloudFront lê (OAC), HTTPS |
| 2 — Backend | ALB + ASG (EC2) | Node.js + Express | EC2 em subnet **privada**; só o ALB alcança as instâncias; sem SSH (acesso via SSM) |
| 3 — Banco | RDS | PostgreSQL 16 | Subnet **privada**; 5432 só a partir das EC2 |

> **Roteamento da API:** o CloudFront tem dois origins — o S3 (site) e o ALB (API).
> Requisições a `/api/*` são encaminhadas ao ALB. Assim o site chama a API na
> **mesma origem HTTPS** (`https://<cloudfront>/api/contacts`), sem *mixed content* nem CORS.
> O backend expõe as rotas tanto em `/` (health check do ALB) quanto em `/api`.

## CI/CD (GitHub Actions + OIDC)

Sem chaves de acesso: os workflows assumem a role `github-actions-desafio1` via OIDC (confiança restrita à branch `main` do repo).

| Workflow | Dispara quando muda | O que faz |
|----------|--------------------|-----------|
| `terraform.yml` | `infra/**` | `plan` + `apply` de toda a infra |
| `deploy-frontend.yml` | `frontend/**` | injeta URL da API no `config.js`, `s3 sync`, invalida CloudFront |
| `deploy-backend.yml` | `backend/**` | empacota, envia ao S3 e dispara o **CodeDeploy** no ASG |

## Estrutura

```
frontend/   Tier 1 — arquivos estáticos (S3)
backend/    Tier 2 — API Express + appspec.yml + scripts/ (hooks CodeDeploy)
infra/      Terraform (network, security, iam, compute, database, frontend, codedeploy)
.github/workflows/  pipelines de infra e deploy
```

## API (CRUD de contatos)

| Método | Rota | Ação |
|--------|------|------|
| GET | `/contacts` | Listar |
| POST | `/contacts` | Criar |
| PUT | `/contacts/:id` | Atualizar |
| DELETE | `/contacts/:id` | Excluir |
| GET | `/health` | Healthcheck (usado pelo target group do ALB) |

Campos: `nome` (obrigatório), `email` (obrigatório, único), `telefone` (opcional).

## Bootstrap (feito uma vez, na SUA conta, fora da pipeline)

Antes de rodar as pipelines, provisione manualmente (via AWS CLI):

1. **Bucket S3 para o state** do Terraform (ex: `meu-tfstate-<seu-account-id>`).
2. **OIDC provider** do GitHub na sua conta:
   ```bash
   aws iam create-open-id-connect-provider \
     --url https://token.actions.githubusercontent.com \
     --client-id-list sts.amazonaws.com \
     --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
   ```
3. **IAM role** que o GitHub Actions assume via OIDC. O `sub` do trust deve casar
   com o SEU repositório. Alguns orgs recebem o `sub` com IDs numéricos
   (`repo:owner@<id>/repo@<id>:ref:refs/heads/main`) — confira em CloudTrail o
   evento `AssumeRoleWithWebIdentity` se der `AccessDenied`. Anexe as permissões
   necessárias (ex: `PowerUserAccess` + `IAMFullAccess` para conta de lab).

## Configuração da pipeline (Secrets do repositório)

Defina estes **secrets** em Settings → Secrets and variables → Actions:

| Secret | Valor |
|--------|-------|
| `AWS_ROLE_ARN` | ARN da role OIDC criada no bootstrap |
| `TF_STATE_BUCKET` | Nome do bucket S3 do state |
| `DB_PASSWORD` | Senha do RDS (use uma senha forte) |

O `terraform init` usa `-backend-config="bucket=..."` (veja `infra/backend.hcl.example`).

## Fluxo de deploy

1. `git push` na `main`:
   - mudou `infra/` → cria/atualiza a infra
   - mudou `backend/` → CodeDeploy nas instâncias
   - mudou `frontend/` → publica no S3 + CloudFront
2. Acesse o site pela URL do output `frontend_url` (CloudFront).
3. A API fica atrás do ALB (output `api_url`), já injetada no `config.js` pela pipeline do front.

> **Ordem no primeiro deploy:** rode primeiro o `terraform.yml` (cria tudo), depois os deploys de back e front — eles dependem dos outputs do Terraform.

## Rodando o backend localmente

```bash
cd backend
cp .env.example .env      # aponte para um Postgres local
npm install
npm run migrate
npm start                 # http://localhost:3000
```

## Destruir tudo

```bash
cd infra
terraform init
terraform destroy -var="db_password=<a senha usada>"
```

---
🤖 Gerado com [Claude Code](https://claude.com/claude-code)
