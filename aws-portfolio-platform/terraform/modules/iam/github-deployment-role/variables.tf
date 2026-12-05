
variable "role_name" {
  description = "Name of the GitHub Actions deployment role."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the GitHub OIDC provider."
  type        = string
}

variable "github_owner" {
  description = "GitHub repository owner or organization."
  type        = string
}

variable "github_repository" {
  description = "GitHub repository name."
  type        = string
}

variable "github_branch" {
  description = "Branch authorized to deploy."
  type        = string
  default     = "main"
}

variable "s3_bucket_arn" {
  description = "ARN of the website S3 bucket."
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "ARN of the CloudFront distribution."
  type        = string
}

variable "max_session_duration" {
  description = "Maximum role session duration in seconds."
  type        = number
  default     = 3600

  validation {
    condition = (
      var.max_session_duration >= 3600 &&
      var.max_session_duration <= 43200
    )
    error_message = "Session duration must be between 3600 and 43200 seconds."
  }
}

variable "tags" {
  description = "Tags applied to the IAM role."
  type        = map(string)
  default     = {}
}
