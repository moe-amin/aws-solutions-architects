output "website_bucket_name" {
  description = "Name of the production website S3 bucket."
  value       = module.website_bucket.bucket_name
}

output "website_bucket_arn" {
  description = "ARN of the production website S3 bucket."
  value       = module.website_bucket.bucket_arn
}

output "website_bucket_domain_name" {
  description = "Regional domain name of the production website bucket."
  value       = module.website_bucket.bucket_regional_domain_name
}

output "certificate_arn" {
  description = "ARN of the ACM certificate for the production website."
  value       = module.acm_certificate.certificate_arn

}
output "certificate_domain_validation_options" {
  description = "DNS validation records required by ACM for the production website."
  value       = module.acm_certificate.domain_validation_options

}

output "validation_record_fqdns" {
  description = "Fully qualified DNS names of the ACM validation records for the production website."
  value       = module.route53_certificate_validation.validation_record_fqdns
}


# --------------------------------------------------
# GITHUB ACTIONS DEPLOYMENT ROLE
# --------------------------------------------------

# ARN used by GitHub Actions to assume the deployment role.
output "github_deployment_role_arn" {
  description = "IAM role ARN assumed by GitHub Actions for website deployment."
  value       = module.github_deployment_role.role_arn
}

# Name of the IAM deployment role.
output "github_deployment_role_name" {
  description = "Name of the GitHub Actions deployment IAM role."
  value       = module.github_deployment_role.role_name
}
