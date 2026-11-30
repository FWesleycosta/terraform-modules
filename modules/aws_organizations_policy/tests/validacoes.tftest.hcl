mock_provider "aws" {}

variables {
  name    = "DenyLeaveOrganization"
  type    = "SERVICE_CONTROL_POLICY"
  content = "{\"Version\":\"2012-10-17\",\"Statement\":[]}"
}

run "nome_vazio" {
  command = plan
  variables {
    name = " "
  }
  expect_failures = [var.name]
}

run "descricao_longa" {
  command = plan
  variables {
    description = join("", [for i in range(513) : "a"])
  }
  expect_failures = [var.description]
}

run "tipo_invalido" {
  command = plan
  variables {
    type = "IAM_POLICY"
  }
  expect_failures = [var.type]
}

run "conteudo_invalido" {
  command = plan
  variables {
    content = "isto não é JSON"
  }
  expect_failures = [var.content]
}

run "target_invalido" {
  command = plan
  variables {
    target_ids = { x = "arn:aws:organizations::111111111111:ou/o-x/ou-x" }
  }
  expect_failures = [var.target_ids]
}
