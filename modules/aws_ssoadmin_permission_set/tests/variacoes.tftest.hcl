mock_provider "aws" {}

variables {
  instance_arn = "arn:aws:sso:::instance/ssoins-0123456789abcdef"
  name         = "Governanca"
}

run "completo" {
  command = plan

  variables {
    description      = "Governança da conta management"
    session_duration = "PT8H"
    managed_policy_arns = [
      "arn:aws:iam::aws:policy/ReadOnlyAccess",
      "arn:aws:iam::aws:policy/job-function/Billing",
    ]
    inline_policy = jsonencode({
      Version   = "2012-10-17"
      Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Resource = "*" }]
    })
    account_assignments = {
      admins_prod = { principal_type = "GROUP", principal_id = "11111111-2222-3333-4444-555555555555", account_id = "111111111111" }
      fulano_dev  = { principal_type = "USER", principal_id = "9067a1b2c3-66666666-7777-8888-9999-000000000000", account_id = "222222222222" }
    }
    tags = { Component = "identity-center" }
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this.session_duration == "PT8H"
    error_message = "session_duration deve usar o valor informado."
  }

  assert {
    condition = toset(keys(aws_ssoadmin_managed_policy_attachment.this)) == toset([
      "arn:aws:iam::aws:policy/ReadOnlyAccess",
      "arn:aws:iam::aws:policy/job-function/Billing",
    ])
    error_message = "Cada managed policy deve virar um attachment, com o ARN como chave."
  }

  assert {
    condition     = length(aws_ssoadmin_permission_set_inline_policy.this) == 1
    error_message = "Com inline_policy, a policy inline deve ser criada."
  }

  assert {
    condition     = toset(keys(aws_ssoadmin_account_assignment.this)) == toset(["admins_prod", "fulano_dev"])
    error_message = "Cada vínculo deve usar a chave informada em account_assignments."
  }

  assert {
    condition     = aws_ssoadmin_account_assignment.this["fulano_dev"].principal_type == "USER" && aws_ssoadmin_account_assignment.this["fulano_dev"].target_id == "222222222222"
    error_message = "O vínculo deve usar o principal_type e a conta informados."
  }

  assert {
    condition     = alltrue([for a in aws_ssoadmin_account_assignment.this : a.target_type == "AWS_ACCOUNT"])
    error_message = "Todo vínculo deve ter target_type AWS_ACCOUNT."
  }
}

run "duracao_com_minutos" {
  command = plan

  variables {
    session_duration = "PT1H30M"
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this.session_duration == "PT1H30M"
    error_message = "session_duration deve aceitar horas com minutos."
  }
}

run "duracao_maxima" {
  command = plan

  variables {
    session_duration = "PT12H"
  }

  assert {
    condition     = aws_ssoadmin_permission_set.this.session_duration == "PT12H"
    error_message = "session_duration deve aceitar PT12H."
  }
}
