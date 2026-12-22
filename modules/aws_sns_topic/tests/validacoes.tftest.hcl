mock_provider "aws" {}

variables {
  name              = "topico-de-teste"
  kms_master_key_id = "alias/topicos"
}

run "nome_com_espaco" {
  command = plan
  variables {
    name = "topico de teste"
  }
  expect_failures = [var.name]
}

run "nome_fifo" {
  command = plan
  variables {
    name = "topico-de-teste.fifo"
  }
  expect_failures = [var.name]
}

run "fifo_sem_sufixo_no_nome" {
  command = plan
  variables {
    fifo_topic = true
  }
  expect_failures = [var.name]
}

run "regiao_invalida" {
  command = plan
  variables {
    region = "virginia"
  }
  expect_failures = [var.region]
}

run "deduplicacao_sem_fifo" {
  command = plan
  variables {
    content_based_deduplication = true
  }
  expect_failures = [var.content_based_deduplication]
}

run "escopo_de_vazao_sem_fifo" {
  command = plan
  variables {
    fifo_throughput_scope = "Topic"
  }
  expect_failures = [var.fifo_throughput_scope]
}

run "escopo_de_vazao_invalido" {
  command = plan
  variables {
    name                  = "topico-de-teste.fifo"
    fifo_topic            = true
    fifo_throughput_scope = "Queue"
  }
  expect_failures = [var.fifo_throughput_scope]
}

run "arquivamento_sem_fifo" {
  command = plan
  variables {
    archive_policy = "{\"MessageRetentionPeriod\":30}"
  }
  expect_failures = [var.archive_policy]
}

run "arquivamento_acima_do_limite" {
  command = plan
  variables {
    name           = "topico-de-teste.fifo"
    fifo_topic     = true
    archive_policy = "{\"MessageRetentionPeriod\":366}"
  }
  expect_failures = [var.archive_policy]
}

run "policy_de_entrega_que_nao_e_json" {
  command = plan
  variables {
    delivery_policy = "nao e json"
  }
  expect_failures = [var.delivery_policy]
}

run "policy_de_entrega_com_fifo" {
  command = plan
  variables {
    name            = "topico-de-teste.fifo"
    fifo_topic      = true
    delivery_policy = "{\"http\":{}}"
  }
  expect_failures = [var.delivery_policy]
}

run "logs_com_protocolo_desconhecido" {
  command = plan
  variables {
    delivery_logs = { email = { failure_role_arn = "arn:aws:iam::111122223333:role/logs" } }
  }
  expect_failures = [var.delivery_logs]
}

run "logs_sem_role" {
  command = plan
  variables {
    delivery_logs = { sqs = {} }
  }
  expect_failures = [var.delivery_logs]
}

run "logs_com_role_invalida" {
  command = plan
  variables {
    delivery_logs = { sqs = { failure_role_arn = "minha-role" } }
  }
  expect_failures = [var.delivery_logs]
}

run "logs_com_amostragem_acima_de_100" {
  command = plan
  variables {
    delivery_logs = { sqs = { success_role_arn = "arn:aws:iam::111122223333:role/logs", success_sample_rate = 101 } }
  }
  expect_failures = [var.delivery_logs]
}

run "logs_com_amostragem_sem_role_de_sucesso" {
  command = plan
  variables {
    delivery_logs = { sqs = { failure_role_arn = "arn:aws:iam::111122223333:role/logs", success_sample_rate = 10 } }
  }
  expect_failures = [var.delivery_logs]
}

run "assinatura_invalida" {
  command = plan
  variables {
    signature_version = 3
  }
  expect_failures = [var.signature_version]
}

run "rastreamento_invalido" {
  command = plan
  variables {
    tracing_config = "Ativo"
  }
  expect_failures = [var.tracing_config]
}

run "mensagem_acima_do_limite" {
  command = plan
  variables {
    maximum_message_size = 1048577
  }
  expect_failures = [var.maximum_message_size]
}

run "nome_de_exibicao_vazio" {
  command = plan
  variables {
    display_name = ""
  }
  expect_failures = [var.display_name]
}

run "chave_kms_invalida" {
  command = plan
  variables {
    kms_master_key_id = "minha-chave"
  }
  expect_failures = [var.kms_master_key_id]
}

run "chave_gerenciada_pela_aws" {
  command = plan
  variables {
    kms_master_key_id = "alias/aws/sns"
  }
  expect_failures = [var.kms_master_key_id]
}

run "chave_gerenciada_pela_aws_por_arn" {
  command = plan
  variables {
    kms_master_key_id = "arn:aws:kms:us-east-1:111122223333:alias/aws/sns"
  }
  expect_failures = [var.kms_master_key_id]
}

run "policy_que_nao_e_json" {
  command = plan
  variables {
    policy = "nao e json"
  }
  expect_failures = [var.policy]
}
