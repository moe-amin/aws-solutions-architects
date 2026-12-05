variable "zone_id" {
  description = "Route 53 hosted zone ID."
  type        = string
}

variable "domain_validation_options" {
  description = "ACM certificate DNS validation records."
  type = map(object({
    name   = string
    type   = string
    record = string
  }))
}