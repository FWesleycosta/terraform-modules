mock_provider "aws" {}

variables {
  name   = "minha-policy"
  policy = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:ListAllMyBuckets\",\"Resource\":\"*\"}]}"
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_iam_policy.this.name == "minha-policy"
    error_message = "A policy deve usar exatamente o name informado."
  }

  assert {
    condition     = aws_iam_policy.this.path == "/"
    error_message = "path deve ser / por padrão."
  }

  assert {
    condition     = aws_iam_policy.this.description == null
    error_message = "Sem description, a policy não deve ter descrição."
  }
}

run "com_caminho_e_tags" {
  command = plan

  variables {
    path        = "/plataforma/"
    description = "Limite das roles dos buckets"
    tags        = { Component = "crossplane" }
  }

  assert {
    condition     = aws_iam_policy.this.path == "/plataforma/"
    error_message = "path deve ser o informado."
  }

  assert {
    condition     = aws_iam_policy.this.tags["Component"] == "crossplane"
    error_message = "As tags devem chegar à policy."
  }
}
