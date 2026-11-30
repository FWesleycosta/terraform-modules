variable "instance_arn" {
  description = "ARN da instância do IAM Identity Center (ex.: one(data.aws_ssoadmin_instances.this.arns))."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:sso:::instance/(sso)?ins-[a-zA-Z0-9-.]{16}$", var.instance_arn))
    error_message = "instance_arn deve ser o ARN de uma instância do Identity Center (arn:<partição>:sso:::instance/ssoins-<id>)."
  }
}

variable "name" {
  description = "Nome do permission set, exibido no portal de acesso. De 1 a 32 caracteres: letras, números e os símbolos + = , . @ - _."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9+=,.@_-]{1,32}$", var.name))
    error_message = "name deve ter de 1 a 32 caracteres (letras, números e + = , . @ - _)."
  }
}

variable "description" {
  description = "Descrição do permission set (até 700 caracteres)."
  type        = string
  default     = null

  validation {
    # try: na 1.11 o || não faz curto-circuito e length(null) falharia.
    condition     = var.description == null || try(length(var.description) >= 1 && length(var.description) <= 700, false)
    error_message = "description deve ter de 1 a 700 caracteres."
  }
}

variable "session_duration" {
  description = "Duração da sessão no formato ISO 8601, de PT1H a PT12H, em horas com minutos opcionais (ex.: PT8H, PT1H30M)."
  type        = string
  default     = "PT1H"
  nullable    = false

  validation {
    # 1 a 11 horas com minutos opcionais (1 a 59), ou exatamente PT12H.
    condition     = can(regex("^PT(([1-9]|1[01])H(([1-9]|[1-5][0-9])M)?|12H)$", var.session_duration))
    error_message = "session_duration deve ficar entre PT1H e PT12H, no formato PTnH ou PTnHnM (ex.: PT8H, PT1H30M)."
  }
}

variable "managed_policy_arns" {
  description = "ARNs de policies gerenciadas pela AWS anexadas ao permission set (ex.: arn:aws:iam::aws:policy/ReadOnlyAccess). A AWS aceita até 20 por permission set."
  type        = set(string)
  default     = []
  nullable    = false

  validation {
    condition     = alltrue([for arn in var.managed_policy_arns : can(regex("^arn:aws[a-z-]*:iam::aws:policy/.+$", arn))])
    error_message = "managed_policy_arns deve conter apenas ARNs de policies gerenciadas pela AWS (arn:<partição>:iam::aws:policy/<nome>)."
  }

  validation {
    condition     = length(var.managed_policy_arns) <= 20
    error_message = "managed_policy_arns aceita no máximo 20 policies."
  }
}

variable "inline_policy" {
  description = "Policy inline do permission set, em JSON (ex.: data.aws_iam_policy_document.x.json ou jsonencode(...)). Com null, nenhuma policy inline é criada."
  type        = string
  default     = null

  validation {
    condition     = var.inline_policy == null || can(jsondecode(var.inline_policy))
    error_message = "inline_policy deve ser um documento JSON válido."
  }
}

variable "account_assignments" {
  description = <<-EOT
    Vínculos do permission set com contas AWS. A chave do mapa é um identificador fixo do vínculo (ex.: admins_homelab), usado no for_each; trocar a chave recria o vínculo.
    - principal_type: USER ou GROUP.
    - principal_id: ID do usuário ou grupo no Identity Store (ex.: aws_identitystore_group.x.group_id).
    - account_id: ID da conta AWS, com 12 dígitos.
  EOT
  type = map(object({
    principal_type = string
    principal_id   = string
    account_id     = string
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for a in values(var.account_assignments) : contains(["USER", "GROUP"], a.principal_type)])
    error_message = "account_assignments[*].principal_type deve ser USER ou GROUP."
  }

  validation {
    condition     = alltrue([for a in values(var.account_assignments) : can(regex("^[0-9]{12}$", a.account_id))])
    error_message = "account_assignments[*].account_id deve ter 12 dígitos."
  }
}

variable "tags" {
  description = "Tags aplicadas ao permission set (os demais recursos do módulo não aceitam tags)."
  type        = map(string)
  default     = {}
  nullable    = false
}
