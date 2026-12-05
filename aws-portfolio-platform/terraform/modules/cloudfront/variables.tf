variable "origin_bucket_domain_name" {
  description = "Regional S3 REST API endpoint used as the CloudFront origin."
  type        = string
}

variable "origin_bucket_id" {
  description = "ID of the private S3 bucket used as the CloudFront origin."
  type        = string
}

variable "domain_names" {
  description = "Custom domain names associated with the CloudFront distribution."
  type        = list(string)
}

variable "acm_certificate_arn" {
  description = "ARN of the ACM certificate issued in us-east-1."
  type        = string
}

variable "price_class" {
  description = "CloudFront price class controlling edge-location coverage."
  type        = string
  default     = "PriceClass_100"
}

variable "tags" {
  description = "Tags applied to supported CloudFront resources."
  type        = map(string)
  default     = {}
}