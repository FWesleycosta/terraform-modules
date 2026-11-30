mock_provider "aws" {}

variables {
  instance_arn = "arn:aws:sso:::instance/ssoins-0123456789abcdef"
  name         = "ReadOnly"
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_ssoadmin_permission_set.this.name == "ReadOnly"
    error_message = "O permission set deve usar exatamente o name informado."
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this.session_duration == "PT1H"
    error_message = "session_duration deve ser PT1H por padrão, igual à AWS."
  }

  assert {
    condition     = length(aws_ssoadmin_managed_policy_attachment.this) == 0
    error_message = "Sem managed_policy_arns, nenhuma policy gerenciada deve ser anexada."
  }

  assert {
    condition     = length(aws_ssoadmin_permission_set_inline_policy.this) == 0
    error_message = "Sem inline_policy, nenhuma policy inline deve ser criada."
  }

  assert {
    condition     = length(aws_ssoadmin_account_assignment.this) == 0
    error_message = "Sem account_assignments, nenhum vínculo deve ser criado."
  }
}
