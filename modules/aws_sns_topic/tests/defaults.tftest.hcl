mock_provider "aws" {}

variables {
  name              = "topico-de-teste"
  kms_master_key_id = "alias/topicos"
}

override_resource {
  target = aws_sns_topic.this
  values = {
    arn = "arn:aws:sns:us-east-1:111122223333:topico-de-teste"
  }
}

# O mock gera uma string aleatória para json; o aws_sns_topic_policy exige JSON válido no apply.
override_data {
  target = data.aws_iam_policy_document.this
  values = {
    json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
  }
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_sns_topic.this.name == "topico-de-teste"
    error_message = "O tópico deve usar exatamente o name informado."
  }

  assert {
    condition     = aws_sns_topic.this.kms_master_key_id == "alias/topicos"
    error_message = "O tópico deve ser criptografado com a chave informada."
  }

  assert {
    condition     = aws_sns_topic.this.display_name == null
    error_message = "Sem display_name, o tópico não deve ter nome de exibição."
  }

  assert {
    condition     = toset([for s in data.aws_iam_policy_document.this.statement : s.sid]) == toset(["DenyInsecureTransport"])
    error_message = "A policy deve negar publicação sem TLS."
  }

  assert {
    condition     = length(data.aws_iam_policy_document.this.source_policy_documents) == 0
    error_message = "Sem policy adicional, nada deve ser mesclado."
  }

  assert {
    condition     = aws_sns_topic.this.fifo_topic == false && aws_sns_topic.this.content_based_deduplication == false
    error_message = "Por padrão, o tópico não deve ser FIFO."
  }

  assert {
    condition     = aws_sns_topic.this.signature_version == 2
    error_message = "Por padrão, as mensagens devem ser assinadas com SHA256."
  }

  assert {
    condition     = aws_sns_topic.this.sqs_success_feedback_role_arn == null && aws_sns_topic.this.http_failure_feedback_role_arn == null
    error_message = "Por padrão, nenhum log de entrega deve ser ligado."
  }
}

run "outputs" {
  command = apply

  assert {
    condition     = output.arn == "arn:aws:sns:us-east-1:111122223333:topico-de-teste"
    error_message = "output.arn deve ser o ARN do tópico."
  }

  assert {
    condition     = output.name == "topico-de-teste"
    error_message = "output.name deve ser o nome do tópico."
  }

  assert {
    condition     = aws_sns_topic_policy.this.arn == output.arn
    error_message = "A policy deve ser aplicada ao tópico do módulo."
  }
}
