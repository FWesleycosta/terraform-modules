mock_provider "aws" {}

run "issuer_host_sem_esquema" {
  command = plan

  variables {
    url = "https://oidc.exemplo.com/clusters/lab"
  }

  assert {
    condition     = output.issuer_host == "oidc.exemplo.com/clusters/lab"
    error_message = "issuer_host deve ser a url sem https://, com o caminho mantido."
  }

  assert {
    condition     = output.url == "https://oidc.exemplo.com/clusters/lab"
    error_message = "url deve devolver a url informada."
  }
}
