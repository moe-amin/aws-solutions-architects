locals {
  domain_names = [
    var.domain_name,
    "www.${var.domain_name}"
  ]

  common_tags = {
    Project     = var.project_name
    ManagedBy   = "Terraform"
    Environment = var.environment
  }
}
