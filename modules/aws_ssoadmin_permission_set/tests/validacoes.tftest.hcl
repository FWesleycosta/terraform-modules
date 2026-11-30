mock_provider "aws" {}

variables {
  instance_arn = "arn:aws:sso:::instance/ssoins-0123456789abcdef"
  name         = "ReadOnly"
}

run "instance_arn_invalido" {
  command = plan
  variables {
    instance_arn = "arn:aws:iam::123456789012:role/x"
  }
  expect_failures = [var.instance_arn]
}

run "nome_longo" {
  command = plan
  variables {
    name = "UmNomeDePermissionSetComMaisDe32Caracteres"
  }
  expect_failures = [var.name]
}

run "nome_com_espaco" {
  command = plan
  variables {
    name = "Read Only"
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

run "duracao_acima_de_12h" {
  command = plan
  variables {
    session_duration = "PT12H30M"
  }
  expect_failures = [var.session_duration]
}

run "duracao_abaixo_de_1h" {
  command = plan
  variables {
    session_duration = "PT30M"
  }
  expect_failures = [var.session_duration]
}

run "duracao_sem_numero_de_minutos" {
  command = plan
  variables {
    session_duration = "PT1HM"
  }
  expect_failures = [var.session_duration]
}

run "policy_gerenciada_do_cliente" {
  command = plan
  variables {
    managed_policy_arns = ["arn:aws:iam::123456789012:policy/MinhaPolicy"]
  }
  expect_failures = [var.managed_policy_arns]
}

run "inline_policy_invalida" {
  command = plan
  variables {
    inline_policy = "isto não é JSON"
  }
  expect_failures = [var.inline_policy]
}

run "principal_type_invalido" {
  command = plan
  variables {
    account_assignments = {
      x = { principal_type = "ROLE", principal_id = "r-1", account_id = "111111111111" }
    }
  }
  expect_failures = [var.account_assignments]
}

run "conta_invalida" {
  command = plan
  variables {
    account_assignments = {
      x = { principal_type = "GROUP", principal_id = "g-1", account_id = "1234" }
    }
  }
  expect_failures = [var.account_assignments]
}
