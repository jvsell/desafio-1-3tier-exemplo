# ---------------------------------------------------------------------------
# Tier 3 — RDS PostgreSQL (subnets privadas)
# ---------------------------------------------------------------------------
resource "aws_db_subnet_group" "rds" {
  name       = "${var.project_name}-rds-subnets"
  subnet_ids = aws_subnet.private[*].id
  tags       = { Name = "${var.project_name}-rds-subnets" }
}

resource "aws_db_instance" "postgres" {
  identifier             = "${var.project_name}-db"
  engine                 = "postgres"
  engine_version         = "16"
  instance_class         = var.db_instance_class
  allocated_storage      = 20
  storage_type           = "gp2"
  db_name                = var.db_name
  username               = var.db_username
  password               = var.db_password
  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false
  skip_final_snapshot    = true
  multi_az               = false
  tags                   = { Name = "${var.project_name}-db" }
}

# ---------------------------------------------------------------------------
# Config da app no SSM Parameter Store.
# As instâncias leem estes parâmetros no hook do CodeDeploy para montar o .env,
# evitando segredos no user_data ou no repositório.
# ---------------------------------------------------------------------------
resource "aws_ssm_parameter" "db_host" {
  name  = "/${var.project_name}/DB_HOST"
  type  = "String"
  value = aws_db_instance.postgres.address
}

resource "aws_ssm_parameter" "db_name" {
  name  = "/${var.project_name}/DB_NAME"
  type  = "String"
  value = var.db_name
}

resource "aws_ssm_parameter" "db_user" {
  name  = "/${var.project_name}/DB_USER"
  type  = "String"
  value = var.db_username
}

resource "aws_ssm_parameter" "db_password" {
  name  = "/${var.project_name}/DB_PASSWORD"
  type  = "SecureString"
  value = var.db_password
}

resource "aws_ssm_parameter" "app_port" {
  name  = "/${var.project_name}/APP_PORT"
  type  = "String"
  value = tostring(var.app_port)
}

# Permite às instâncias lerem apenas os parâmetros deste projeto.
data "aws_iam_policy_document" "ec2_ssm_read" {
  statement {
    actions   = ["ssm:GetParameter", "ssm:GetParameters", "ssm:GetParametersByPath"]
    resources = ["arn:aws:ssm:${var.aws_region}:*:parameter/${var.project_name}/*"]
  }
}

resource "aws_iam_role_policy" "ec2_ssm_read" {
  name   = "${var.project_name}-ssm-read"
  role   = aws_iam_role.ec2.id
  policy = data.aws_iam_policy_document.ec2_ssm_read.json
}
