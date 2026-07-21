# ---------------------------------------------------------------------------
# Security Groups — cadeia ALB -> EC2 -> RDS
# ---------------------------------------------------------------------------

# ALB: público, aceita HTTP do mundo.
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "ALB publico"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project_name}-alb-sg" }
}

# EC2 (ASG): recebe tráfego SOMENTE do ALB. Sem SSH (acesso via SSM).
resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-ec2-sg"
  description = "Instancias do ASG - so recebem do ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "App vindo do ALB"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project_name}-ec2-sg" }
}

# RDS: 5432 SOMENTE do SG das EC2.
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "PostgreSQL acessivel apenas pelas EC2"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL das EC2"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project_name}-rds-sg" }
}
