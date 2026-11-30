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

variable "name" {
  description = "Nome da política de exemplo."
  type        = string
  default     = "ExemploDenyLeaveOrganization"
  nullable    = false
}

variable "tags" {
  description = "Tags aplicadas à política."
  type        = map(string)
  default = {
    Environment = "exemplo"
  }
  nullable = false
}
