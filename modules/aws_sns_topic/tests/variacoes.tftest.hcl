mock_provider "aws" {}

variables {
  name              = "topico-de-teste"
  kms_master_key_id = "alias/topicos"
}

run "chave_por_arn_nome_de_exibicao_e_tags" {
  command = plan

  variables {
    display_name      = "Alertas"
    kms_master_key_id = "arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    tags              = { Component = "alertas" }
  }

  assert {
    condition     = aws_sns_topic.this.kms_master_key_id == "arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    error_message = "A chave KMS informada deve ser usada."
  }

  assert {
    condition     = aws_sns_topic.this.display_name == "Alertas"
    error_message = "display_name deve ser o informado."
  }

  assert {
    condition     = aws_sns_topic.this.tags["Component"] == "alertas"
    error_message = "As tags devem chegar ao tópico."
  }
}

run "chave_por_id" {
  command = plan

  variables {
    kms_master_key_id = "1234abcd-12ab-34cd-56ef-1234567890ab"
  }

  assert {
    condition     = aws_sns_topic.this.kms_master_key_id == "1234abcd-12ab-34cd-56ef-1234567890ab"
    error_message = "O ID da chave KMS deve ser aceito."
  }
}

run "topico_fifo" {
  command = plan

  variables {
    name                        = "topico-de-teste.fifo"
    fifo_topic                  = true
    content_based_deduplication = true
    fifo_throughput_scope       = "MessageGroup"
    archive_policy              = jsonencode({ MessageRetentionPeriod = 30 })
  }

  assert {
    condition     = aws_sns_topic.this.name == "topico-de-teste.fifo" && aws_sns_topic.this.fifo_topic
    error_message = "O tópico deve ser FIFO, com o sufixo .fifo."
  }

  assert {
    condition     = aws_sns_topic.this.content_based_deduplication
    error_message = "A deduplicação por conteúdo deve ser ligada."
  }

  assert {
    condition     = aws_sns_topic.this.fifo_throughput_scope == "MessageGroup"
    error_message = "O escopo de vazão deve ser o informado."
  }

  assert {
    condition     = jsondecode(aws_sns_topic.this.archive_policy).MessageRetentionPeriod == 30
    error_message = "A policy de arquivamento deve ser a informada."
  }
}

run "regiao_propria" {
  command = plan

  variables {
    region = "sa-east-1"
  }

  assert {
    condition     = aws_sns_topic.this.region == "sa-east-1" && aws_sns_topic_policy.this.region == "sa-east-1"
    error_message = "O tópico e a policy devem ficar na região informada."
  }
}

run "entrega_rastreamento_e_tamanho" {
  command = plan

  variables {
    delivery_policy      = jsonencode({ http = { disableSubscriptionOverrides = true } })
    signature_version    = 1
    tracing_config       = "Active"
    maximum_message_size = 1048576
  }

  assert {
    condition     = jsondecode(aws_sns_topic.this.delivery_policy).http.disableSubscriptionOverrides
    error_message = "A policy de entrega deve ser a informada."
  }

  assert {
    condition     = aws_sns_topic.this.signature_version == 1
    error_message = "A versão da assinatura deve ser a informada."
  }

  assert {
    condition     = aws_sns_topic.this.tracing_config == "Active"
    error_message = "O rastreamento deve ser o informado."
  }

  assert {
    condition     = aws_sns_topic.this.maximum_message_size == 1048576
    error_message = "O tamanho máximo da mensagem deve ser o informado."
  }
}

# Cada protocolo usa valores próprios, para pegar troca de argumentos entre eles.
run "logs_de_entrega" {
  command = plan

  variables {
    delivery_logs = {
      application = { success_role_arn = "arn:aws:iam::111122223333:role/app-ok", success_sample_rate = 1, failure_role_arn = "arn:aws:iam::111122223333:role/app-falha" }
      firehose    = { success_role_arn = "arn:aws:iam::111122223333:role/firehose-ok", success_sample_rate = 2, failure_role_arn = "arn:aws:iam::111122223333:role/firehose-falha" }
      http        = { success_role_arn = "arn:aws:iam::111122223333:role/http-ok", success_sample_rate = 3, failure_role_arn = "arn:aws:iam::111122223333:role/http-falha" }
      lambda      = { success_role_arn = "arn:aws:iam::111122223333:role/lambda-ok", success_sample_rate = 4, failure_role_arn = "arn:aws:iam::111122223333:role/lambda-falha" }
      sqs         = { success_role_arn = "arn:aws:iam::111122223333:role/sqs-ok", success_sample_rate = 5, failure_role_arn = "arn:aws:iam::111122223333:role/sqs-falha" }
    }
  }

  assert {
    condition = [
      aws_sns_topic.this.application_success_feedback_role_arn,
      aws_sns_topic.this.firehose_success_feedback_role_arn,
      aws_sns_topic.this.http_success_feedback_role_arn,
      aws_sns_topic.this.lambda_success_feedback_role_arn,
      aws_sns_topic.this.sqs_success_feedback_role_arn,
    ] == [for p in ["app", "firehose", "http", "lambda", "sqs"] : "arn:aws:iam::111122223333:role/${p}-ok"]
    error_message = "Cada protocolo deve usar a própria role de sucesso."
  }

  assert {
    condition = [
      aws_sns_topic.this.application_failure_feedback_role_arn,
      aws_sns_topic.this.firehose_failure_feedback_role_arn,
      aws_sns_topic.this.http_failure_feedback_role_arn,
      aws_sns_topic.this.lambda_failure_feedback_role_arn,
      aws_sns_topic.this.sqs_failure_feedback_role_arn,
    ] == [for p in ["app", "firehose", "http", "lambda", "sqs"] : "arn:aws:iam::111122223333:role/${p}-falha"]
    error_message = "Cada protocolo deve usar a própria role de falha."
  }

  assert {
    condition = join(",", [
      aws_sns_topic.this.application_success_feedback_sample_rate,
      aws_sns_topic.this.firehose_success_feedback_sample_rate,
      aws_sns_topic.this.http_success_feedback_sample_rate,
      aws_sns_topic.this.lambda_success_feedback_sample_rate,
      aws_sns_topic.this.sqs_success_feedback_sample_rate,
    ]) == "1,2,3,4,5"
    error_message = "Cada protocolo deve usar a própria amostragem."
  }
}

run "policy_adicional" {
  command = plan

  variables {
    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Sid       = "PublicacaoPeloCloudWatch"
        Effect    = "Allow"
        Action    = "sns:Publish"
        Resource  = "arn:aws:sns:us-east-1:111122223333:topico-de-teste"
        Principal = { Service = "cloudwatch.amazonaws.com" }
      }]
    })
  }

  assert {
    condition     = length(data.aws_iam_policy_document.this.source_policy_documents) == 1
    error_message = "A policy adicional deve ser mesclada ao documento do módulo."
  }

  assert {
    condition     = length(data.aws_iam_policy_document.this.statement) == 1
    error_message = "O statement de TLS do módulo deve continuar presente."
  }
}
