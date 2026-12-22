mock_provider "aws" {
  # O mock gera uma string aleatória para json; o aws_kms_key exige JSON válido.
  mock_data "aws_iam_policy_document" {
    defaults = {
      json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
    }
  }
}

variables {
  name = "chave-de-teste"
}

run "nome_com_espaco" {
  command = plan
  variables {
    name = "chave de teste"
  }
  expect_failures = [var.name]
}

run "nome_com_prefixo_alias" {
  command = plan
  variables {
    name = "alias/chave-de-teste"
  }
  expect_failures = [var.name]
}

run "nome_reservado_pela_aws" {
  command = plan
  variables {
    name = "aws/sns"
  }
  expect_failures = [var.name]
}

run "descricao_vazia" {
  command = plan
  variables {
    description = ""
  }
  expect_failures = [var.description]
}

run "regiao_invalida" {
  command = plan
  variables {
    region = "virginia"
  }
  expect_failures = [var.region]
}

run "policy_que_nao_e_json" {
  command = plan
  variables {
    policy = "nao e json"
  }
  expect_failures = [var.policy]
}

run "uso_invalido" {
  command = plan
  variables {
    key_usage = "ENCRYPT"
  }
  expect_failures = [var.key_usage]
}

run "tipo_incompativel_com_o_uso" {
  command = plan
  variables {
    key_usage                = "SIGN_VERIFY"
    customer_master_key_spec = "HMAC_256"
    enable_key_rotation      = false
  }
  expect_failures = [var.customer_master_key_spec]
}

run "rotacao_em_chave_assimetrica" {
  command = plan
  variables {
    customer_master_key_spec = "RSA_4096"
  }
  expect_failures = [var.enable_key_rotation]
}

run "rotacao_abaixo_do_minimo" {
  command = plan
  variables {
    rotation_period_in_days = 89
  }
  expect_failures = [var.rotation_period_in_days]
}

run "intervalo_com_rotacao_desligada" {
  command = plan
  variables {
    enable_key_rotation     = false
    rotation_period_in_days = 180
  }
  expect_failures = [var.rotation_period_in_days]
}

run "exclusao_abaixo_do_minimo" {
  command = plan
  variables {
    deletion_window_in_days = 6
  }
  expect_failures = [var.deletion_window_in_days]
}
