mock_provider "aws" {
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

run "opcoes_da_chave_simetrica" {
  command = plan

  variables {
    name                    = "time/chave-de-teste"
    description             = "Chave de teste."
    region                  = "sa-east-1"
    multi_region            = true
    rotation_period_in_days = 180
    deletion_window_in_days = 7
    tags                    = { Component = "teste" }
  }

  assert {
    condition     = aws_kms_alias.this.name == "alias/time/chave-de-teste"
    error_message = "O nome deve aceitar barras."
  }

  assert {
    condition     = aws_kms_key.this.description == "Chave de teste."
    error_message = "A descrição deve ser a informada."
  }

  assert {
    condition     = aws_kms_key.this.region == "sa-east-1" && aws_kms_alias.this.region == "sa-east-1"
    error_message = "A chave e o alias devem ficar na região informada."
  }

  assert {
    condition     = aws_kms_key.this.multi_region
    error_message = "A chave deve ser multirregional."
  }

  assert {
    condition     = aws_kms_key.this.rotation_period_in_days == 180 && aws_kms_key.this.deletion_window_in_days == 7
    error_message = "Os prazos de rotação e de exclusão devem ser os informados."
  }

  assert {
    condition     = aws_kms_key.this.tags["Component"] == "teste"
    error_message = "As tags devem chegar à chave."
  }
}

run "chave_de_assinatura" {
  command = plan

  variables {
    key_usage                = "SIGN_VERIFY"
    customer_master_key_spec = "ECC_NIST_P256"
    enable_key_rotation      = false
  }

  assert {
    condition     = aws_kms_key.this.key_usage == "SIGN_VERIFY" && aws_kms_key.this.customer_master_key_spec == "ECC_NIST_P256"
    error_message = "O uso e o tipo da chave devem ser os informados."
  }

  assert {
    condition     = !aws_kms_key.this.enable_key_rotation
    error_message = "A rotação automática deve ficar desligada."
  }
}

run "chave_hmac" {
  command = plan

  variables {
    key_usage                = "GENERATE_VERIFY_MAC"
    customer_master_key_spec = "HMAC_256"
    enable_key_rotation      = false
  }

  assert {
    condition     = aws_kms_key.this.customer_master_key_spec == "HMAC_256"
    error_message = "A chave HMAC deve ser aceita."
  }
}

run "policy_adicional" {
  command = plan

  variables {
    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Sid       = "UsoPeloCloudWatch"
        Effect    = "Allow"
        Action    = ["kms:Decrypt", "kms:GenerateDataKey*"]
        Resource  = "*"
        Principal = { Service = "cloudwatch.amazonaws.com" }
      }]
    })
  }

  assert {
    condition     = length(data.aws_iam_policy_document.this.source_policy_documents) == 1
    error_message = "A policy adicional deve ser mesclada ao documento do módulo."
  }

  assert {
    condition     = one(data.aws_iam_policy_document.this.statement).sid == "AdministracaoPelaConta"
    error_message = "O statement de administração da conta deve continuar presente."
  }
}

# Tipo mais novo da lista: confirma que o provider em uso também o aceita.
run "chave_edwards" {
  command = plan

  variables {
    key_usage                = "SIGN_VERIFY"
    customer_master_key_spec = "ECC_NIST_EDWARDS25519"
    enable_key_rotation      = false
  }

  assert {
    condition     = aws_kms_key.this.customer_master_key_spec == "ECC_NIST_EDWARDS25519"
    error_message = "A chave Edwards25519 deve ser aceita."
  }
}
