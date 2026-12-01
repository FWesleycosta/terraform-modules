mock_provider "aws" {}

variables {
  name               = "minha-role"
  assume_role_policy = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
}

run "nome_longo" {
  command = plan
  variables {
    name = "uma-role-com-um-nome-comprido-demais-para-o-limite-de-64-caracteres-do-iam"
  }
  expect_failures = [var.name]
}

run "nome_com_espaco" {
  command = plan
  variables {
    name = "minha role"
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

run "path_sem_barra_final" {
  command = plan
  variables {
    path = "/plataforma"
  }
  expect_failures = [var.path]
}

run "trust_policy_invalida" {
  command = plan
  variables {
    assume_role_policy = "isto não é JSON"
  }
  expect_failures = [var.assume_role_policy]
}

run "sessao_abaixo_de_1h" {
  command = plan
  variables {
    max_session_duration = 1800
  }
  expect_failures = [var.max_session_duration]
}

run "sessao_acima_de_12h" {
  command = plan
  variables {
    max_session_duration = 50000
  }
  expect_failures = [var.max_session_duration]
}

run "boundary_que_nao_e_policy" {
  command = plan
  variables {
    permissions_boundary = "arn:aws:iam::123456789012:role/outra"
  }
  expect_failures = [var.permissions_boundary]
}

run "managed_policy_invalida" {
  command = plan
  variables {
    managed_policy_arns = ["ReadOnlyAccess"]
  }
  expect_failures = [var.managed_policy_arns]
}

run "inline_policy_invalida" {
  command = plan
  variables {
    inline_policies = {
      quebrada = "isto não é JSON"
    }
  }
  expect_failures = [var.inline_policies]
}

run "inline_policy_nome_invalido" {
  command = plan
  variables {
    inline_policies = {
      "nome com espaço" = "{}"
    }
  }
  expect_failures = [var.inline_policies]
}
