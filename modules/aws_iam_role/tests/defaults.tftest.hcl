mock_provider "aws" {}

variables {
  name               = "minha-role"
  assume_role_policy = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"},\"Action\":\"sts:AssumeRole\"}]}"
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_iam_role.this.name == "minha-role"
    error_message = "A role deve usar exatamente o name informado."
  }

  assert {
    condition     = aws_iam_role.this.path == "/"
    error_message = "path deve ser / por padrão."
  }

  assert {
    condition     = aws_iam_role.this.max_session_duration == 3600
    error_message = "max_session_duration deve ser 3600 por padrão, igual à AWS."
  }

  assert {
    condition     = aws_iam_role.this.permissions_boundary == null
    error_message = "Sem permissions_boundary, a role não deve ter boundary."
  }

  assert {
    condition     = length(aws_iam_role_policy_attachment.this) == 0
    error_message = "Sem managed_policy_arns, nenhuma policy deve ser anexada."
  }

  assert {
    condition     = length(aws_iam_role_policy.this) == 0
    error_message = "Sem inline_policies, nenhuma policy inline deve ser criada."
  }
}
