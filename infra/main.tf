# Recursos utilitários compartilhados.
# A infra está dividida por responsabilidade:
#   network.tf   -> VPC, subnets, IGW, NAT, route tables
#   security.tf  -> Security Groups
#   compute.tf   -> ALB, Launch Template, Auto Scaling Group
#   database.tf  -> RDS PostgreSQL
#   frontend.tf  -> S3 + CloudFront
#   codedeploy.tf-> App e Deployment Group do CodeDeploy
#   iam.tf       -> Instance profile e roles de serviço

data "aws_availability_zones" "available" {
  state = "available"
}

resource "random_id" "suffix" {
  byte_length = 4
}
