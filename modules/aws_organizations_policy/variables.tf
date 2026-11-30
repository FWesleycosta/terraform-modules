variable "name" {
  description = "Nome da política na AWS Organizations (de 1 a 128 caracteres)."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) >= 1 && length(var.name) <= 128
    error_message = "name deve ter de 1 a 128 caracteres."
  }
}

variable "description" {
  description = "Descrição da política (até 512 caracteres)."
  type        = string
  default     = null

  validation {
    # try: na 1.11 o || não faz curto-circuito e length(null) falharia.
    condition     = var.description == null || try(length(var.description) <= 512, false)
    error_message = "description deve ter no máximo 512 caracteres."
  }
}

variable "type" {
  description = "Tipo da política: SERVICE_CONTROL_POLICY, RESOURCE_CONTROL_POLICY, TAG_POLICY, BACKUP_POLICY, AISERVICES_OPT_OUT_POLICY, CHATBOT_POLICY ou DECLARATIVE_POLICY_EC2. O tipo precisa estar habilitado na root da Organization."
  type        = string
  nullable    = false

  validation {
    condition = contains([
      "SERVICE_CONTROL_POLICY",
      "RESOURCE_CONTROL_POLICY",
      "TAG_POLICY",
      "BACKUP_POLICY",
      "AISERVICES_OPT_OUT_POLICY",
      "CHATBOT_POLICY",
      "DECLARATIVE_POLICY_EC2",
    ], var.type)
    error_message = "type deve ser SERVICE_CONTROL_POLICY, RESOURCE_CONTROL_POLICY, TAG_POLICY, BACKUP_POLICY, AISERVICES_OPT_OUT_POLICY, CHATBOT_POLICY ou DECLARATIVE_POLICY_EC2."
  }
}

variable "content" {
  description = "Conteúdo da política em JSON (ex.: jsonencode(...) ou data.aws_iam_policy_document.x.minified_json). A sintaxe depende do type; SCPs e RCPs aceitam até 5.120 caracteres."
  type        = string
  nullable    = false

  validation {
    condition     = can(jsondecode(var.content))
    error_message = "content deve ser um documento JSON válido."
  }
}

variable "target_ids" {
  description = "Onde a política é anexada. A chave do mapa é um identificador fixo do attachment (ex.: workloads), usado no for_each; trocar a chave recria o attachment. O valor é o ID da root (r-...), de uma OU (ou-...) ou de uma conta (12 dígitos)."
  type        = map(string)
  default     = {}
  nullable    = false

  validation {
    condition = alltrue([
      for id in values(var.target_ids) :
      can(regex("^(r-[0-9a-z]{4,32}|ou-[0-9a-z]{4,32}-[a-z0-9]{8,32}|[0-9]{12})$", id))
    ])
    error_message = "target_ids aceita só IDs de root (r-...), de OU (ou-...-...) ou de conta (12 dígitos)."
  }
}

variable "tags" {
  description = "Tags aplicadas à política (os attachments não aceitam tags)."
  type        = map(string)
  default     = {}
  nullable    = false
}
