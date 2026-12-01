mock_provider "aws" {}

variables {
  url = "https://meu-bucket.s3.us-east-1.amazonaws.com"
}

run "url_sem_https" {
  command = plan
  variables {
    url = "http://meu-bucket.s3.us-east-1.amazonaws.com"
  }
  expect_failures = [var.url]
}

run "url_com_barra_no_final" {
  command = plan
  variables {
    url = "https://meu-bucket.s3.us-east-1.amazonaws.com/"
  }
  expect_failures = [var.url]
}

run "url_com_espaco" {
  command = plan
  variables {
    url = "https://meu bucket.s3.amazonaws.com"
  }
  expect_failures = [var.url]
}

run "client_id_list_vazio" {
  command = plan
  variables {
    client_id_list = []
  }
  expect_failures = [var.client_id_list]
}

run "audience_vazia" {
  command = plan
  variables {
    client_id_list = [""]
  }
  expect_failures = [var.client_id_list]
}

run "thumbprint_curto" {
  command = plan
  variables {
    thumbprint_list = ["abc123"]
  }
  expect_failures = [var.thumbprint_list]
}

run "thumbprints_demais" {
  command = plan
  variables {
    thumbprint_list = [
      "0000000000000000000000000000000000000001",
      "0000000000000000000000000000000000000002",
      "0000000000000000000000000000000000000003",
      "0000000000000000000000000000000000000004",
      "0000000000000000000000000000000000000005",
      "0000000000000000000000000000000000000006",
    ]
  }
  expect_failures = [var.thumbprint_list]
}
