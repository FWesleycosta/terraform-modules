variable "name" {
  description = "Nome da chave, sem o prefixo alias/. Vira o alias alias/<name>. De 1 a 250 caracteres: letras, números, barras, hífens e sublinhados. Trocar recria só o alias, e não a chave."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9/_-]{1,250}$", var.name))
    error_message = "name deve ter de 1 a 250 caracteres (letras, números, barras, hífens e sublinhados)."
  }

  validation {
    condition     = !startswith(var.name, "alias/") && !startswith(var.name, "aws/")
    error_message = "name não pode começar com alias/ (o módulo já inclui) nem com aws/ (reservado pela AWS)."
  }
}

variable "description" {
  description = "Descrição da chave (até 8192 caracteres)."
  type        = string
  default     = null

  validation {
    condition     = var.description == null ? true : length(var.description) >= 1 && length(var.description) <= 8192
    error_message = "description deve ter de 1 a 8192 caracteres."
  }
}

variable "region" {
  description = "Região AWS da chave e do alias. Com null, usa a região do provider. Trocar recria a chave."
  type        = string
  default     = null

  validation {
    condition     = var.region == null ? true : can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "policy" {
  description = "Policy adicional da chave, em JSON (ex.: data.aws_iam_policy_document.exemplo.json). É mesclada com o statement do módulo que dá a administração à própria conta (sid AdministracaoPelaConta). Em resources, use \"*\", que significa a própria chave."
  type        = string
  default     = null

  validation {
    condition     = var.policy == null ? true : can(jsondecode(var.policy))
    error_message = "policy deve ser um documento JSON válido."
  }
}

variable "key_usage" {
  description = "Uso da chave: ENCRYPT_DECRYPT, SIGN_VERIFY, GENERATE_VERIFY_MAC ou KEY_AGREEMENT. Trocar recria a chave."
  type        = string
  default     = "ENCRYPT_DECRYPT"
  nullable    = false

  validation {
    condition     = contains(keys(local.specs_por_uso), var.key_usage)
    error_message = "key_usage deve ser ENCRYPT_DECRYPT, SIGN_VERIFY, GENERATE_VERIFY_MAC ou KEY_AGREEMENT."
  }
}

variable "customer_master_key_spec" {
  description = "Tipo da chave: SYMMETRIC_DEFAULT, RSA_*, ECC_*, HMAC_*, ML_DSA_* ou SM2 (só nas regiões da China). Precisa ser compatível com key_usage. Trocar recria a chave."
  type        = string
  default     = "SYMMETRIC_DEFAULT"
  nullable    = false

  validation {
    # key_usage inválido já falha na validação dele.
    condition     = contains(lookup(local.specs_por_uso, var.key_usage, [var.customer_master_key_spec]), var.customer_master_key_spec)
    error_message = "customer_master_key_spec não é aceito com esse key_usage. ENCRYPT_DECRYPT: SYMMETRIC_DEFAULT, RSA_* ou SM2. SIGN_VERIFY: RSA_*, ECC_*, ML_DSA_* ou SM2. GENERATE_VERIFY_MAC: HMAC_*. KEY_AGREEMENT: ECC_NIST_P256, ECC_NIST_P384, ECC_NIST_P521 ou SM2."
  }
}

variable "multi_region" {
  description = "Cria uma chave multirregional primária, que pode ser replicada em outras regiões (as réplicas ficam fora do módulo). Trocar recria a chave."
  type        = bool
  default     = false
  nullable    = false
}

variable "enable_key_rotation" {
  description = "Liga a rotação automática do material da chave. Só existe para SYMMETRIC_DEFAULT: nos outros tipos, use false."
  type        = bool
  default     = true
  nullable    = false

  validation {
    condition     = !var.enable_key_rotation || var.customer_master_key_spec == "SYMMETRIC_DEFAULT"
    error_message = "enable_key_rotation só é aceito com customer_master_key_spec = SYMMETRIC_DEFAULT. Para os outros tipos, use enable_key_rotation = false."
  }
}

variable "rotation_period_in_days" {
  description = "Intervalo da rotação automática, de 90 a 2560 dias. Com null, a AWS usa 365. Exige enable_key_rotation."
  type        = number
  default     = null

  validation {
    condition = var.rotation_period_in_days == null ? true : (
      var.rotation_period_in_days >= 90 && var.rotation_period_in_days <= 2560 && floor(var.rotation_period_in_days) == var.rotation_period_in_days
    )
    error_message = "rotation_period_in_days deve ser um número inteiro de 90 a 2560."
  }

  validation {
    condition     = var.rotation_period_in_days == null || var.enable_key_rotation
    error_message = "rotation_period_in_days exige enable_key_rotation = true."
  }
}

variable "deletion_window_in_days" {
  description = "Dias de espera, de 7 a 30, entre o destroy e a exclusão definitiva da chave. Nesse prazo, a exclusão pode ser cancelada."
  type        = number
  default     = 30
  nullable    = false

  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30 && floor(var.deletion_window_in_days) == var.deletion_window_in_days
    error_message = "deletion_window_in_days deve ser um número inteiro de 7 a 30."
  }
}

variable "tags" {
  description = "Tags aplicadas à chave (o alias não aceita tags)."
  type        = map(string)
  default     = {}
  nullable    = false
}
