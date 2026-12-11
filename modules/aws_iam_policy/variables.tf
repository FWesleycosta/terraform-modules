variable "name" {
  description = "Nome da policy. De 1 a 128 caracteres: letras, números e os símbolos + = , . @ - _. Trocar recria a policy."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9+=,.@_-]{1,128}$", var.name))
    error_message = "name deve ter de 1 a 128 caracteres (letras, números e + = , . @ - _)."
  }
}

variable "description" {
  description = "Descrição da policy (até 1000 caracteres). Trocar recria a policy."
  type        = string
  default     = null

  validation {
    # try: na 1.11 o || não faz curto-circuito e length(null) falharia.
    condition     = var.description == null || try(length(var.description) >= 1 && length(var.description) <= 1000, false)
    error_message = "description deve ter de 1 a 1000 caracteres."
  }
}

variable "path" {
  description = "Caminho da policy no IAM, começando e terminando com barra (ex.: /, /plataforma/)."
  type        = string
  default     = "/"
  nullable    = false

  validation {
    condition     = can(regex("^/([\\x21-\\x7E]*/)?$", var.path)) && length(var.path) <= 512
    error_message = "path deve começar e terminar com barra, sem espaços, até 512 caracteres (ex.: /plataforma/)."
  }
}

variable "policy" {
  description = "Documento da policy em JSON (ex.: data.aws_iam_policy_document.exemplo.json)."
  type        = string
  nullable    = false

  validation {
    condition     = can(jsondecode(var.policy))
    error_message = "policy deve ser um documento JSON válido."
  }
}

variable "tags" {
  description = "Tags aplicadas à policy."
  type        = map(string)
  default     = {}
  nullable    = false
}
