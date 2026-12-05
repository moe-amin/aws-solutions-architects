provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "aws-portfolio-platform"
      Environment = "bootstrap"
      ManagedBy   = "Terraform"
      Component   = "terraform-state"
    }
  }
} 