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

variable "name" {
  description = "Nome da role de exemplo."
  type        = string
  default     = "exemplo-lambda-execucao"
  nullable    = false
}
