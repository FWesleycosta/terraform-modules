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
  description = "Nome do permission set de exemplo (também usado no nome do grupo)."
  type        = string
  default     = "ExemploGovernanca"
  nullable    = false
}

variable "account_id" {
  description = "ID da conta AWS (12 dígitos) que recebe o vínculo do grupo."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "account_id deve ter 12 dígitos."
  }
}

variable "tags" {
  description = "Tags aplicadas ao permission set."
  type        = map(string)
  default = {
    Environment = "exemplo"
  }
  nullable = false
}
