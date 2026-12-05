
variable "bucket_name" {
  description = "Globally unique S3 bucket name for the website."
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "The S3 bucket name must contain between 3 and 63 characters."
  }
}

variable "domain_name" {
  description = "Root domain name for the portfolio website."
  type        = string
}

variable "route53_zone_id" {
  description = "Route 53 hosted zone ID for the domain."
  type        = string
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "production"
}

variable "project_name" {
  description = "Project name used for AWS resource tags."
  type        = string
  default     = "AWS Portfolio Platform"
}

variable "aws_region" {
  description = "AWS region for the main infrastructure."
  type        = string
  default     = "eu-west-1"
}

variable "acm_region" {
  description = "AWS region for the CloudFront ACM certificate."
  type        = string
  default     = "us-east-1"
}


# --------------------------------------------------
# GITHUB ACTIONS DEPLOYMENT CONFIGURATION
# --------------------------------------------------

# GitHub repository owner or organization authorized to deploy.
variable "github_owner" {
  description = "GitHub repository owner or organization."
  type        = string
}

# Repository containing the portfolio platform.
variable "github_repository" {
  description = "GitHub repository name."
  type        = string
}

# Only workflows running from this branch can assume the deployment role.
variable "github_branch" {
  description = "GitHub branch authorized to deploy."
  type        = string
  default     = "main"
}

# Name of the IAM role assumed by GitHub Actions.
variable "github_deployment_role_name" {
  description = "Name of the GitHub Actions deployment IAM role."
  type        = string
  default     = "github-portfolio-deployment"
}
