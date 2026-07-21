terraform {
  # Terraform 1.10+ é necessário para 'use_lockfile' (lock de state via S3, sem DynamoDB).
  required_version = ">= 1.10"

  # State remoto em S3. O nome do bucket varia por conta, então é passado no
  # `terraform init` via -backend-config (veja backend.hcl.example e o README).
  backend "s3" {
    key          = "desafio-1/terraform.tfstate"
    use_lockfile = true
    encrypt      = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}
