
# --------------------------------------------------
# S3 WEBSITE BUCKET
# --------------------------------------------------

module "website_bucket" {
  source = "../../modules/s3"

  bucket_name       = var.bucket_name
  environment       = var.environment
  enable_versioning = true

  tags = local.common_tags
}


# --------------------------------------------------
# ACM CERTIFICATE
# CloudFront certificates must be in us-east-1.
# --------------------------------------------------

module "acm_certificate" {
  source = "../../modules/acm"

  providers = {
    aws = aws.us_east_1
  }

  domain_name               = var.domain_name
  subject_alternative_names = ["www.${var.domain_name}"]

  tags = local.common_tags
}


# --------------------------------------------------
# ROUTE 53 - ACM DNS VALIDATION RECORDS
# --------------------------------------------------

module "route53_certificate_validation" {
  source = "../../modules/route53"

  zone_id = var.route53_zone_id

  domain_validation_options = {
    for dvo in module.acm_certificate.domain_validation_options :
    dvo.domain_name => {
      name   = dvo.resource_record_name
      type   = dvo.resource_record_type
      record = dvo.resource_record_value
    }
  }
}


resource "aws_acm_certificate_validation" "this" {
  provider = aws.us_east_1

  certificate_arn = module.acm_certificate.certificate_arn

  validation_record_fqdns = module.route53_certificate_validation.validation_record_fqdns
}


# --------------------------------------------------
# CLOUDFRONT DISTRIBUTION
# --------------------------------------------------

module "cloudfront" {
  source = "../../modules/cloudfront"

  origin_bucket_domain_name = module.website_bucket.bucket_regional_domain_name
  origin_bucket_id          = module.website_bucket.bucket_id

  domain_names = local.domain_names

  # Wait for ACM DNS validation before creating CloudFront.
  acm_certificate_arn = aws_acm_certificate_validation.this.certificate_arn

  price_class = "PriceClass_100"

  tags = local.common_tags
}


# --------------------------------------------------
# S3 BUCKET POLICY
# Allow HTTPS and CloudFront OAC access only.
# --------------------------------------------------

resource "aws_s3_bucket_policy" "website" {
  bucket = module.website_bucket.bucket_id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"

        Resource = [
          module.website_bucket.bucket_arn,
          "${module.website_bucket.bucket_arn}/*"
        ]

        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      },
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"

        Principal = {
          Service = "cloudfront.amazonaws.com"
        }

        Action   = "s3:GetObject"
        Resource = "${module.website_bucket.bucket_arn}/*"

        Condition = {
          StringEquals = {
            "AWS:SourceArn" = module.cloudfront.distribution_arn
          }
        }
      }
    ]
  })
}


# --------------------------------------------------
# ROUTE 53 - CLOUDFRONT DNS ALIASES
# --------------------------------------------------

# Apex domain - IPv4
resource "aws_route53_record" "apex_a" {
  zone_id = var.route53_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = module.cloudfront.distribution_domain_name
    zone_id                = module.cloudfront.hosted_zone_id
    evaluate_target_health = false
  }
}


# Apex domain - IPv6
resource "aws_route53_record" "apex_aaaa" {
  zone_id = var.route53_zone_id
  name    = var.domain_name
  type    = "AAAA"

  alias {
    name                   = module.cloudfront.distribution_domain_name
    zone_id                = module.cloudfront.hosted_zone_id
    evaluate_target_health = false
  }
}


# WWW subdomain - IPv4
resource "aws_route53_record" "www_a" {
  zone_id = var.route53_zone_id
  name    = "www.${var.domain_name}"
  type    = "A"

  alias {
    name                   = module.cloudfront.distribution_domain_name
    zone_id                = module.cloudfront.hosted_zone_id
    evaluate_target_health = false
  }
}


# WWW subdomain - IPv6
resource "aws_route53_record" "www_aaaa" {
  zone_id = var.route53_zone_id
  name    = "www.${var.domain_name}"
  type    = "AAAA"

  alias {
    name                   = module.cloudfront.distribution_domain_name
    zone_id                = module.cloudfront.hosted_zone_id
    evaluate_target_health = false
  }
}




# Register GitHub Actions as a trusted OIDC identity provider.
# This allows GitHub workflows to authenticate with AWS without storing
# long-lived AWS access keys in GitHub repository secrets.
module "github_oidc" {
  source = "../../modules/iam/github-oidc"

  # Reuse the production environment's standard resource tags.
  tags = local.common_tags
}


# --------------------------------------------------
# GITHUB ACTIONS - DEPLOYMENT IAM ROLE
# --------------------------------------------------

# Creates a dedicated IAM role for website deployments.
# Trust is restricted to the configured GitHub repository and branch.
# Permissions are limited to S3 website deployment and CloudFront invalidation.
module "github_deployment_role" {
  source = "../../modules/iam/github-deployment-role"

  # Identify the GitHub repository authorized to deploy.
  role_name         = var.github_deployment_role_name
  github_owner      = var.github_owner
  github_repository = var.github_repository
  github_branch     = var.github_branch

  # Connect the role to the GitHub OIDC provider.
  oidc_provider_arn = module.github_oidc.provider_arn

  # Restrict deployment permissions to this website's AWS resources.
  s3_bucket_arn               = module.website_bucket.bucket_arn
  cloudfront_distribution_arn = module.cloudfront.distribution_arn

  # Apply the standard production resource tags.
  tags = local.common_tags
}
