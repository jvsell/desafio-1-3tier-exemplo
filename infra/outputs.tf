output "frontend_url" {
  description = "URL do site (CloudFront)"
  value       = "https://${aws_cloudfront_distribution.frontend.domain_name}"
}

output "api_url" {
  description = "URL da API (ALB). Coloque no frontend/config.js"
  value       = "http://${aws_lb.app.dns_name}"
}

output "alb_dns_name" {
  description = "DNS do Application Load Balancer"
  value       = aws_lb.app.dns_name
}

output "s3_frontend_bucket" {
  description = "Bucket do frontend (usado pela pipeline de deploy do front)"
  value       = aws_s3_bucket.frontend.bucket
}

output "cloudfront_distribution_id" {
  description = "ID da distribuição CloudFront (usado para invalidação de cache)"
  value       = aws_cloudfront_distribution.frontend.id
}

output "artifacts_bucket" {
  description = "Bucket dos bundles do CodeDeploy (usado pela pipeline do backend)"
  value       = aws_s3_bucket.artifacts.bucket
}

output "codedeploy_app_name" {
  description = "Nome do aplicativo CodeDeploy"
  value       = aws_codedeploy_app.backend.name
}

output "codedeploy_deployment_group" {
  description = "Nome do deployment group CodeDeploy"
  value       = aws_codedeploy_deployment_group.backend.deployment_group_name
}

output "rds_endpoint" {
  description = "Endpoint do RDS PostgreSQL (privado)"
  value       = aws_db_instance.postgres.address
}
