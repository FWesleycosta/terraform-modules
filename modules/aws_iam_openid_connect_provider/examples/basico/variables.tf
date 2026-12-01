variable "region" {
  description = "Região AWS do provider (o IAM é global, a região só endereça a API)."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "url" {
  description = "URL do issuer OIDC de exemplo (campo iss dos tokens)."
  type        = string
  default     = "https://exemplo-oidc.s3.us-east-1.amazonaws.com"
  nullable    = false
}
