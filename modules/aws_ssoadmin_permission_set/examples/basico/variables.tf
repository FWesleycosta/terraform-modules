variable "region" {
  description = "Região AWS onde está a instância do IAM Identity Center."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "name" {
  description = "Nome do permission set de exemplo."
  type        = string
  default     = "ExemploReadOnly"
  nullable    = false
}

variable "tags" {
  description = "Tags aplicadas ao permission set."
  type        = map(string)
  default = {
    Environment = "exemplo"
  }
  nullable = false
}
