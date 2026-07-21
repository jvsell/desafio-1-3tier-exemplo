variable "aws_region" {
  description = "Região AWS onde tudo será criado"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixo usado para nomear os recursos"
  type        = string
  default     = "contatos-3tier"
}

variable "ec2_instance_type" {
  description = "Tipo das EC2 do Auto Scaling Group (Tier 2)"
  type        = string
  default     = "t3.micro"
}

variable "asg_min_size" {
  description = "Mínimo de instâncias no ASG"
  type        = number
  default     = 1
}

variable "asg_max_size" {
  description = "Máximo de instâncias no ASG"
  type        = number
  default     = 3
}

variable "asg_desired_capacity" {
  description = "Capacidade desejada inicial do ASG"
  type        = number
  default     = 2
}

variable "db_instance_class" {
  description = "Classe da instância RDS (Tier 3). db.t3.micro = free tier"
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Nome do banco de dados"
  type        = string
  default     = "contactsdb"
}

variable "db_username" {
  description = "Usuário master do RDS"
  type        = string
  default     = "appuser"
}

variable "db_password" {
  description = "Senha do RDS. Passe via TF_VAR_db_password (secret na pipeline), nunca comite."
  type        = string
  sensitive   = true
}

variable "app_port" {
  description = "Porta em que a API Express escuta nas instâncias"
  type        = number
  default     = 3000
}
