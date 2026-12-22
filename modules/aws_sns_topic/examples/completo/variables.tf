variable "region" {
  description = "Região AWS onde os tópicos e a chave KMS de exemplo são criados."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "name_prefix" {
  description = "Prefixo do nome dos tópicos e da role de exemplo."
  type        = string
  default     = "exemplo-completo"
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9_-]{1,40}$", var.name_prefix))
    error_message = "name_prefix deve ter de 1 a 40 caracteres (letras, números, hífens e sublinhados)."
  }
}

variable "tags" {
  description = "Tags aplicadas a todos os recursos do exemplo."
  type        = map(string)
  default     = { Component = "exemplo" }
  nullable    = false
}
