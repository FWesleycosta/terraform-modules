variable "region" {
  description = "Região AWS onde o tópico é criado."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "name" {
  description = "Nome do tópico de exemplo."
  type        = string
  default     = "exemplo-topico"
  nullable    = false
}

variable "tags" {
  description = "Tags do tópico de exemplo."
  type        = map(string)
  default     = { Component = "exemplo" }
  nullable    = false
}
