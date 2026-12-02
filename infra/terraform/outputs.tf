output "application_url" {
  description = "URL HTTP pública do Application Load Balancer."
  value       = "http://${aws_lb.main.dns_name}"
}

output "alb_dns_name" {
  description = "DNS público do Application Load Balancer."
  value       = aws_lb.main.dns_name
}

output "ecr_repository_url" {
  description = "URL do repositório ECR para push da imagem Docker."
  value       = aws_ecr_repository.app.repository_url
}

output "ecs_cluster_name" {
  description = "Nome do cluster ECS criado."
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "Nome do serviço ECS criado."
  value       = aws_ecs_service.app.name
}

output "vpc_id" {
  description = "ID da VPC provisionada."
  value       = aws_vpc.main.id
}

output "cloudwatch_log_group" {
  description = "Nome do Log Group no CloudWatch."
  value       = aws_cloudwatch_log_group.app.name
}

output "django_secret_arn" {
  description = "ARN do segredo no AWS Secrets Manager contendo a SECRET_KEY do Django."
  value       = aws_secretsmanager_secret.django_secret_key.arn
}
