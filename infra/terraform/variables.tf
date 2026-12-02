variable "aws_region" {
  description = "Região AWS onde a infraestrutura será provisionada."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nome base do projeto usado como prefixo dos recursos AWS."
  type        = string
  default     = "cacador-de-fantasma"

  validation {
    condition     = length(var.project_name) <= 20 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name deve conter apenas letras minúsculas, números e hífens (máximo de 20 caracteres)."
  }
}

variable "environment" {
  description = "Ambiente de execução (dev, staging ou prod)."
  type        = string
  default     = "prod"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment deve ser 'dev', 'staging' ou 'prod'."
  }
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC principal."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Blocos CIDR das subnets públicas (mínimo 2 AZs para o ALB)."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) >= 2
    error_message = "Forneça pelo menos 2 subnets públicas em AZs distintas para o Application Load Balancer."
  }
}

variable "container_port" {
  description = "Porta exposta pelo container Django/Gunicorn."
  type        = number
  default     = 8000
}

variable "container_image" {
  description = "URI completa da imagem Docker. Se vazio, usa o repositório ECR criado com var.image_tag."
  type        = string
  default     = ""
}

variable "image_tag" {
  description = "Tag da imagem Docker no ECR utilizada quando container_image não é informado."
  type        = string
  default     = "latest"
}

variable "task_cpu" {
  description = "Unidades de CPU da task ECS Fargate (ex.: 256 = 0.25 vCPU)."
  type        = number
  default     = 256
}

variable "task_memory" {
  description = "Memória da task ECS Fargate em MiB (ex.: 512)."
  type        = number
  default     = 512
}

variable "desired_count" {
  description = "Número desejado de tasks ECS. Mantenha em 1 enquanto location_store usar memória local (sem Redis)."
  type        = number
  default     = 1

  validation {
    condition     = var.desired_count >= 0
    error_message = "desired_count não pode ser negativo."
  }
}

variable "log_retention_days" {
  description = "Dias de retenção dos logs da aplicação no CloudWatch Logs."
  type        = number
  default     = 14
}

variable "health_check_path" {
  description = "Endpoint HTTP utilizado no health check do Application Load Balancer."
  type        = string
  default     = "/api/fantasminha-locations/"
}

variable "django_secret_key" {
  description = "SECRET_KEY do Django. Se vazio, uma chave aleatória segura será gerada automaticamente no Secrets Manager."
  type        = string
  sensitive   = true
  default     = ""
}
