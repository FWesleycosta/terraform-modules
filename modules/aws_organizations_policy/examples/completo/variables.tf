variable "region" {
  description = "Região AWS do provider (a AWS Organizations é global, mas o provider exige uma região)."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "name_prefix" {
  description = "Prefixo dos nomes das políticas de exemplo."
  type        = string
  default     = "Exemplo"
  nullable    = false
}

variable "ou_name" {
  description = "Nome de uma OU que fica logo abaixo da root e recebe a Tag Policy."
  type        = string
  nullable    = false
}

variable "allowed_regions" {
  description = "Regiões em que as contas podem operar."
  type        = list(string)
  default     = ["us-east-1"]
  nullable    = false
}

variable "tags" {
  description = "Tags aplicadas às políticas."
  type        = map(string)
  default = {
    Environment = "exemplo"
  }
  nullable = false
}
