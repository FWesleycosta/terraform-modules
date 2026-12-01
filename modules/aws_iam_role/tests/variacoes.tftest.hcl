mock_provider "aws" {}

variables {
  name               = "minha-role"
  assume_role_policy = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"Service\":\"lambda.amazonaws.com\"},\"Action\":\"sts:AssumeRole\"}]}"
}

run "com_anexos" {
  command = plan

  variables {
    managed_policy_arns = [
      "arn:aws:iam::aws:policy/ReadOnlyAccess",
      "arn:aws:iam::123456789012:policy/MinhaPolicy",
    ]
    inline_policies = {
      ler-bucket = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Action\":\"s3:GetObject\",\"Resource\":\"arn:aws:s3:::meu-bucket/*\"}]}"
    }
  }

  assert {
    condition     = length(aws_iam_role_policy_attachment.this) == 2
    error_message = "Cada ARN de managed_policy_arns deve virar um anexo."
  }

  assert {
    condition     = aws_iam_role_policy_attachment.this["arn:aws:iam::123456789012:policy/MinhaPolicy"].policy_arn == "arn:aws:iam::123456789012:policy/MinhaPolicy"
    error_message = "O anexo deve usar o próprio ARN como chave, inclusive para policies da conta."
  }

  assert {
    condition     = aws_iam_role_policy.this["ler-bucket"].name == "ler-bucket"
    error_message = "A chave de inline_policies deve ser o nome da policy inline."
  }
}

run "boundary_path_e_sessao" {
  command = plan

  variables {
    path                 = "/plataforma/"
    max_session_duration = 43200
    permissions_boundary = "arn:aws:iam::aws:policy/PowerUserAccess"
  }

  assert {
    condition     = aws_iam_role.this.path == "/plataforma/"
    error_message = "path informado deve ir sem mudança para a role."
  }

  assert {
    condition     = aws_iam_role.this.max_session_duration == 43200
    error_message = "max_session_duration informado deve ir sem mudança para a role."
  }

  assert {
    condition     = aws_iam_role.this.permissions_boundary == "arn:aws:iam::aws:policy/PowerUserAccess"
    error_message = "permissions_boundary informado deve ir sem mudança para a role."
  }
}
