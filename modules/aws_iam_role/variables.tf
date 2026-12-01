variable "name" {
  description = "Nome da role. De 1 a 64 caracteres: letras, números e os símbolos + = , . @ - _."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9+=,.@_-]{1,64}$", var.name))
    error_message = "name deve ter de 1 a 64 caracteres (letras, números e + = , . @ - _)."
  }
}

variable "description" {
  description = "Descrição da role (até 1000 caracteres)."
  type        = string
  default     = null

  validation {
    # try: na 1.11 o || não faz curto-circuito e length(null) falharia.
    condition     = var.description == null || try(length(var.description) >= 1 && length(var.description) <= 1000, false)
    error_message = "description deve ter de 1 a 1000 caracteres."
  }
}

variable "path" {
  description = "Caminho da role no IAM, começando e terminando com barra (ex.: /, /plataforma/)."
  type        = string
  default     = "/"
  nullable    = false

  validation {
    condition     = can(regex("^/([\\x21-\\x7E]*/)?$", var.path)) && length(var.path) <= 512
    error_message = "path deve começar e terminar com barra, sem espaços, até 512 caracteres (ex.: /plataforma/)."
  }
}

variable "assume_role_policy" {
  description = "Trust policy em JSON: quem pode assumir a role (ex.: data.aws_iam_policy_document.trust.json)."
  type        = string
  nullable    = false

  validation {
    condition     = can(jsondecode(var.assume_role_policy))
    error_message = "assume_role_policy deve ser um documento JSON válido."
  }
}

variable "max_session_duration" {
  description = "Duração máxima da sessão, em segundos, de 3600 (1 h) a 43200 (12 h)."
  type        = number
  default     = 3600
  nullable    = false

  validation {
    condition     = var.max_session_duration >= 3600 && var.max_session_duration <= 43200 && floor(var.max_session_duration) == var.max_session_duration
    error_message = "max_session_duration deve ser um inteiro entre 3600 e 43200."
  }
}

variable "permissions_boundary" {
  description = "ARN da policy usada como permissions boundary (limite máximo do que a role pode fazer). Com null, sem boundary."
  type        = string
  default     = null

  validation {
    condition     = var.permissions_boundary == null || can(regex("^arn:aws[a-z-]*:iam::(aws|[0-9]{12}):policy/.+$", var.permissions_boundary))
    error_message = "permissions_boundary deve ser o ARN de uma policy (arn:<partição>:iam::<aws ou conta>:policy/<nome>)."
  }
}

variable "managed_policy_arns" {
  description = "ARNs de policies gerenciadas (da AWS ou da conta) anexadas à role. A cota padrão da AWS é 10 por role, ampliável até 20."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for arn in var.managed_policy_arns : can(regex("^arn:aws[a-z-]*:iam::(aws|[0-9]{12}):policy/.+$", arn))])
    error_message = "managed_policy_arns deve conter apenas ARNs de policies (arn:<partição>:iam::<aws ou conta>:policy/<nome>)."
  }

  validation {
    condition     = length(var.managed_policy_arns) <= 20
    error_message = "managed_policy_arns aceita no máximo 20 policies."
  }
}

variable "inline_policies" {
  description = "Policies inline da role. A chave é o nome da policy (usado no for_each; trocar a chave recria a policy) e o valor, o documento em JSON."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition     = alltrue([for k, v in var.inline_policies : can(regex("^[a-zA-Z0-9+=,.@_-]{1,128}$", k)) && can(jsondecode(v))])
    error_message = "inline_policies deve ter nomes de 1 a 128 caracteres (letras, números e + = , . @ - _) e documentos JSON válidos."
  }
}

variable "tags" {
  description = "Tags aplicadas à role (os anexos de policy não aceitam tags)."
  type        = map(string)
  default     = {}
  nullable    = false
}
