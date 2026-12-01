mock_provider "aws" {}

variables {
  url = "https://meu-bucket.s3.us-east-1.amazonaws.com"
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_iam_openid_connect_provider.this.url == "https://meu-bucket.s3.us-east-1.amazonaws.com"
    error_message = "O OIDC Provider deve usar exatamente a url informada."
  }

  assert {
    condition     = toset(aws_iam_openid_connect_provider.this.client_id_list) == toset(["sts.amazonaws.com"])
    error_message = "client_id_list deve ser só sts.amazonaws.com por padrão."
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.this.tags) == 0
    error_message = "Sem tags informadas, o OIDC Provider não deve receber tags."
  }
}

run "thumbprints_informados" {
  command = plan

  variables {
    thumbprint_list = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"]
  }

  assert {
    condition     = aws_iam_openid_connect_provider.this.thumbprint_list == tolist(["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"])
    error_message = "thumbprint_list informado deve ir sem mudança para o recurso."
  }
}
