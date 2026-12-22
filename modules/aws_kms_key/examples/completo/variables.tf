variable "region" {
  description = "Região AWS onde as chaves são criadas."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "name_prefix" {
  description = "Prefixo do nome das chaves de exemplo."
  type        = string
  default     = "exemplo-completo"
  nullable    = false
}

variable "tags" {
  description = "Tags aplicadas a todas as chaves do exemplo."
  type        = map(string)
  default     = { Component = "exemplo" }
  nullable    = false
}
