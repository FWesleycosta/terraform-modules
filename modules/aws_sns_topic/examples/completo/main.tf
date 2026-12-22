# Dois tópicos com a mesma chave KMS: um FIFO de alta vazão e um padrão com
# retentativas HTTP/S, logs de entrega, rastreamento e mensagens maiores.

module "chave_dos_topicos" {
  source = "../../../aws_kms_key"

  name        = "${var.name_prefix}-topicos"
  description = "Criptografia dos tópicos de exemplo do módulo aws_sns_topic."
  region      = var.region

  tags = var.tags
}

module "role_logs_de_entrega" {
  source = "../../../aws_iam_role"

  name               = "${var.name_prefix}-logs-de-entrega"
  description        = "Permite ao SNS gravar os logs de entrega no CloudWatch Logs."
  assume_role_policy = data.aws_iam_policy_document.confianca_sns.json

  inline_policies = {
    logs-de-entrega = data.aws_iam_policy_document.logs_de_entrega.json
  }

  tags = var.tags
}

module "topico_fifo" {
  source = "../.."

  name              = "${var.name_prefix}-pedidos.fifo"
  region            = var.region
  kms_master_key_id = module.chave_dos_topicos.arn

  fifo_topic                  = true
  content_based_deduplication = true
  fifo_throughput_scope       = "MessageGroup"

  tags = var.tags
}

module "topico_padrao" {
  source = "../.."

  name                 = local.topico_padrao_name
  display_name         = "Eventos"
  region               = var.region
  kms_master_key_id    = module.chave_dos_topicos.arn
  tracing_config       = "Active"
  maximum_message_size = 262144

  delivery_policy = jsonencode({
    http = {
      defaultHealthyRetryPolicy = {
        minDelayTarget     = 5
        maxDelayTarget     = 60
        numRetries         = 5
        numNoDelayRetries  = 0
        numMinDelayRetries = 0
        numMaxDelayRetries = 0
        backoffFunction    = "exponential"
      }
      disableSubscriptionOverrides = false
    }
  })

  delivery_logs = {
    http = {
      failure_role_arn = module.role_logs_de_entrega.arn
    }
    sqs = {
      success_role_arn    = module.role_logs_de_entrega.arn
      success_sample_rate = 10
      failure_role_arn    = module.role_logs_de_entrega.arn
    }
  }

  tags = var.tags
}
