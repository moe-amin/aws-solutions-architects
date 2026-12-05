
variable "url" {
  description = "OIDC identity provider URL."
  type        = string
  default     = "https://token.actions.githubusercontent.com"
}

variable "client_id_list" {
  description = "Allowed OIDC token audiences."
  type        = list(string)
  default     = ["sts.amazonaws.com"]
}

variable "tags" {
  description = "Tags applied to the OIDC provider."
  type        = map(string)
  default     = {}
}
