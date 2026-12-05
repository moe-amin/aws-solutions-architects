variable "bucket_name" {
  description = "Globally unique name of the S3 bucket."
  type        = string
}

variable "environment" {
  description = "Deployment environment, such as production or staging."
  type        = string
  default     = "production"
}

variable "enable_versioning" {
  description = "Whether to enable S3 bucket versioning."
  type        = bool
  default     = true 
}

variable "tags" {
  description = "Tags to apply to the S3 bucket and its resources."
  type        = map(string)
  default = {

  }
}
