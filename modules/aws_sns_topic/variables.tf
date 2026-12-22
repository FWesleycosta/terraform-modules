variable "name" {
  description = "Nome do tópico. De 1 a 256 caracteres: letras, números, hífens e sublinhados. Com fifo_topic, precisa terminar em .fifo (o sufixo conta no limite). Trocar recria o tópico."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex(var.fifo_topic ? "^[a-zA-Z0-9_-]+\\.fifo$" : "^[a-zA-Z0-9_-]+$", var.name)) && length(var.name) <= 256
    error_message = "name deve ter de 1 a 256 caracteres (letras, números, hífens e sublinhados), com o sufixo .fifo se, e somente se, fifo_topic for true."
  }
}

variable "region" {
  description = "Região AWS do tópico. Com null, usa a região do provider. A chave KMS precisa estar na mesma região. Trocar recria o tópico."
  type        = string
  default     = null

  validation {
    condition     = var.region == null ? true : can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "display_name" {
  description = "Nome de exibição do tópico, usado como remetente em e-mails e SMS (até 100 caracteres)."
  type        = string
  default     = null

  validation {
    condition     = var.display_name == null || try(length(var.display_name) >= 1 && length(var.display_name) <= 100, false)
    error_message = "display_name deve ter de 1 a 100 caracteres."
  }
}

variable "kms_master_key_id" {
  description = "Chave KMS própria que criptografa o tópico: ARN, ID ou alias (alias/<nome>). Chaves gerenciadas pela AWS (alias/aws/...) não são aceitas, porque com elas serviços como CloudWatch e EventBridge não conseguem publicar."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(alias/.+|(mrk-)?[a-f0-9-]{32,36}|arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:(key|alias)/.+)$", var.kms_master_key_id))
    error_message = "kms_master_key_id deve ser um alias (alias/<nome>), um ID de chave ou um ARN de chave ou alias KMS."
  }

  validation {
    condition     = !can(regex("(^|:)alias/aws/", var.kms_master_key_id))
    error_message = "kms_master_key_id deve ser uma chave própria, e não uma gerenciada pela AWS (alias/aws/...)."
  }
}

variable "policy" {
  description = "Policy adicional do tópico, em JSON (ex.: data.aws_iam_policy_document.exemplo.json). É mesclada com o statement do módulo que nega publicação sem TLS. Pode usar o output arn do próprio módulo em resources."
  type        = string
  default     = null

  validation {
    condition     = var.policy == null || can(jsondecode(var.policy))
    error_message = "policy deve ser um documento JSON válido."
  }
}

variable "fifo_topic" {
  description = "Cria um tópico FIFO, com ordem e deduplicação de mensagens. Tópicos FIFO não entregam em HTTP/S, e-mail, SMS nem aplicativos móveis. Trocar recria o tópico."
  type        = bool
  default     = false
  nullable    = false
}

variable "content_based_deduplication" {
  description = "Deduplica as mensagens pelo hash do conteúdo, sem exigir MessageDeduplicationId em cada publicação. Só para tópicos FIFO."
  type        = bool
  default     = false
  nullable    = false

  validation {
    condition     = !var.content_based_deduplication || var.fifo_topic
    error_message = "content_based_deduplication só pode ser usado com fifo_topic = true."
  }
}

variable "fifo_throughput_scope" {
  description = "Escopo da vazão e da deduplicação: Topic (tópico inteiro) ou MessageGroup (por grupo de mensagens, com vazão maior). Com null, a AWS define o valor. Só para tópicos FIFO."
  type        = string
  default     = null

  validation {
    condition     = var.fifo_throughput_scope == null ? true : contains(["Topic", "MessageGroup"], var.fifo_throughput_scope)
    error_message = "fifo_throughput_scope deve ser Topic ou MessageGroup."
  }

  validation {
    condition     = var.fifo_throughput_scope == null || var.fifo_topic
    error_message = "fifo_throughput_scope só pode ser usado com fifo_topic = true."
  }
}

variable "archive_policy" {
  description = "Policy de arquivamento de mensagens, em JSON, com a retenção em dias, de 1 a 365 (ex.: jsonencode({ MessageRetentionPeriod = 30 })). Só para tópicos FIFO. O arquivamento precisa ser desativado antes de destruir o tópico."
  type        = string
  default     = null

  validation {
    condition = var.archive_policy == null ? true : try(
      tonumber(jsondecode(var.archive_policy).MessageRetentionPeriod) >= 1 &&
      tonumber(jsondecode(var.archive_policy).MessageRetentionPeriod) <= 365,
      false
    )
    error_message = "archive_policy deve ser um JSON com MessageRetentionPeriod de 1 a 365 dias."
  }

  validation {
    condition     = var.archive_policy == null || var.fifo_topic
    error_message = "archive_policy só pode ser usado com fifo_topic = true."
  }
}

variable "delivery_policy" {
  description = "Policy de entrega em JSON, com as retentativas e os limites das entregas HTTP/S. Não pode ser usada com fifo_topic, porque tópicos FIFO não entregam em HTTP/S."
  type        = string
  default     = null

  validation {
    condition     = var.delivery_policy == null || can(jsondecode(var.delivery_policy))
    error_message = "delivery_policy deve ser um documento JSON válido."
  }

  validation {
    condition     = var.delivery_policy == null || !var.fifo_topic
    error_message = "delivery_policy não pode ser usado com fifo_topic = true."
  }
}

variable "delivery_logs" {
  description = <<-EOT
    Logs de entrega no CloudWatch Logs, por protocolo: application, firehose, http, lambda ou sqs. Mapa vazio não liga nenhum log.
    - success_role_arn: ARN da role que o SNS assume para registrar as entregas com sucesso.
    - success_sample_rate: porcentagem das entregas com sucesso registradas, de 0 a 100. Exige success_role_arn.
    - failure_role_arn: ARN da role que o SNS assume para registrar as falhas (todas são registradas).
  EOT
  type = map(object({
    success_role_arn    = optional(string)
    success_sample_rate = optional(number)
    failure_role_arn    = optional(string)
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for protocolo in keys(var.delivery_logs) : contains(["application", "firehose", "http", "lambda", "sqs"], protocolo)])
    error_message = "As chaves de delivery_logs devem ser application, firehose, http, lambda ou sqs."
  }

  validation {
    condition     = alltrue([for log in values(var.delivery_logs) : log.success_role_arn != null || log.failure_role_arn != null])
    error_message = "Cada protocolo de delivery_logs precisa de success_role_arn, failure_role_arn ou ambos."
  }

  validation {
    condition = alltrue(flatten([
      for log in values(var.delivery_logs) : [
        for arn in [log.success_role_arn, log.failure_role_arn] :
        arn == null ? true : can(regex("^arn:aws[a-z-]*:iam::[0-9]{12}:role/.+$", arn))
      ]
    ]))
    error_message = "success_role_arn e failure_role_arn de delivery_logs devem ser ARNs de role do IAM."
  }

  validation {
    condition = alltrue([
      for log in values(var.delivery_logs) :
      log.success_sample_rate == null ? true : (
        log.success_sample_rate >= 0 && log.success_sample_rate <= 100 && floor(log.success_sample_rate) == log.success_sample_rate
      )
    ])
    error_message = "success_sample_rate de delivery_logs deve ser um número inteiro de 0 a 100."
  }

  validation {
    condition     = alltrue([for log in values(var.delivery_logs) : log.success_sample_rate == null || log.success_role_arn != null])
    error_message = "success_sample_rate de delivery_logs exige success_role_arn."
  }
}

variable "signature_version" {
  description = "Versão da assinatura das mensagens enviadas pelo SNS: 1 (SHA1) ou 2 (SHA256). Quem verifica a assinatura precisa aceitar a versão escolhida."
  type        = number
  default     = 2
  nullable    = false

  validation {
    condition     = contains([1, 2], var.signature_version)
    error_message = "signature_version deve ser 1 (SHA1) ou 2 (SHA256)."
  }
}

variable "tracing_config" {
  description = "Rastreamento no X-Ray: PassThrough (só repassa o contexto recebido) ou Active (o SNS também gera segmentos). Com null, a AWS define o valor."
  type        = string
  default     = null

  validation {
    condition     = var.tracing_config == null ? true : contains(["PassThrough", "Active"], var.tracing_config)
    error_message = "tracing_config deve ser PassThrough ou Active."
  }
}

variable "maximum_message_size" {
  description = "Tamanho máximo da mensagem em bytes, de 1024 a 1048576 (1 MiB). Com null, a AWS usa 262144 (256 KiB). Acima de 256 KiB, o tópico aceita até 100 assinaturas, só de SQS, Lambda ou Firehose."
  type        = number
  default     = null

  validation {
    condition = var.maximum_message_size == null ? true : (
      var.maximum_message_size >= 1024 && var.maximum_message_size <= 1048576 && floor(var.maximum_message_size) == var.maximum_message_size
    )
    error_message = "maximum_message_size deve ser um número inteiro de 1024 a 1048576."
  }
}

variable "tags" {
  description = "Tags aplicadas ao tópico."
  type        = map(string)
  default     = {}
  nullable    = false
}
