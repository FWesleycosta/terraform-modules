mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "111122223333"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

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

override_resource {
  target = aws_kms_key.this
  values = {
    arn    = "arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    key_id = "1234abcd-12ab-34cd-56ef-1234567890ab"
  }
}

override_resource {
  target = aws_kms_alias.this
  values = {
    arn = "arn:aws:kms:us-east-1:111122223333:alias/chave-de-teste"
  }
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_kms_alias.this.name == "alias/chave-de-teste"
    error_message = "O alias deve ser alias/<name>."
  }

  assert {
    condition     = aws_kms_key.this.enable_key_rotation
    error_message = "A rotação automática deve vir ligada."
  }

  assert {
    condition     = aws_kms_key.this.deletion_window_in_days == 30
    error_message = "A espera para exclusão deve ser de 30 dias."
  }

  assert {
    condition     = aws_kms_key.this.key_usage == "ENCRYPT_DECRYPT" && aws_kms_key.this.customer_master_key_spec == "SYMMETRIC_DEFAULT"
    error_message = "Por padrão, a chave deve ser simétrica de criptografia."
  }

  assert {
    condition     = !aws_kms_key.this.multi_region
    error_message = "Por padrão, a chave deve ser regional."
  }

  assert {
    condition     = one(one(data.aws_iam_policy_document.this.statement).principals).identifiers == toset(["arn:aws:iam::111122223333:root"])
    error_message = "A administração da chave deve ficar com a própria conta."
  }

  assert {
    condition     = length(data.aws_iam_policy_document.this.source_policy_documents) == 0
    error_message = "Sem policy adicional, nada deve ser mesclado."
  }
}

run "outputs" {
  command = apply

  assert {
    condition     = output.arn == "arn:aws:kms:us-east-1:111122223333:key/1234abcd-12ab-34cd-56ef-1234567890ab"
    error_message = "output.arn deve ser o ARN da chave."
  }

  assert {
    condition     = output.key_id == "1234abcd-12ab-34cd-56ef-1234567890ab" && aws_kms_alias.this.target_key_id == output.key_id
    error_message = "output.key_id deve ser o ID da chave, e o alias deve apontar para ela."
  }

  assert {
    condition     = output.alias_name == "alias/chave-de-teste"
    error_message = "output.alias_name deve ser o nome do alias."
  }

  assert {
    condition     = output.alias_arn == "arn:aws:kms:us-east-1:111122223333:alias/chave-de-teste"
    error_message = "output.alias_arn deve ser o ARN do alias."
  }
}
