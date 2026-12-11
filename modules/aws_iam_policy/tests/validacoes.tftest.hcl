mock_provider "aws" {}

variables {
  name   = "minha-policy"
  policy = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
}

run "nome_com_espaco" {
  command = plan
  variables {
    name = "minha policy"
  }
  expect_failures = [var.name]
}

run "caminho_sem_barra_final" {
  command = plan
  variables {
    path = "/plataforma"
  }
  expect_failures = [var.path]
}

run "policy_que_nao_e_json" {
  command = plan
  variables {
    policy = "nao e json"
  }
  expect_failures = [var.policy]
}

run "descricao_vazia" {
  command = plan
  variables {
    description = ""
  }
  expect_failures = [var.description]
}
