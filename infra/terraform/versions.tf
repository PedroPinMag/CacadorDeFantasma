terraform {
  required_version = ">= 1.6.0"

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

  # Exemplo de backend remoto (descomente e ajuste para uso em equipe/produção):
  # backend "s3" {
  #   bucket         = "meu-bucket-terraform-state"
  #   key            = "cacador-de-fantasma/prod/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  #   encrypt        = true
  # }
}
