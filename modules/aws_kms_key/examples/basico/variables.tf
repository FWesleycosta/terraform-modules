variable "region" {
  description = "Região AWS onde a chave é criada."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "name" {
  description = "Nome da chave de exemplo."
  type        = string
  default     = "exemplo-chave"
  nullable    = false
}

variable "tags" {
  description = "Tags da chave de exemplo."
  type        = map(string)
  default     = { Component = "exemplo" }
  nullable    = false
}
