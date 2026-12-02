provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = "CacadorDeFantasma"
    }
  }
}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  app_image   = var.container_image != "" ? var.container_image : "${aws_ecr_repository.app.repository_url}:${var.image_tag}"
}
