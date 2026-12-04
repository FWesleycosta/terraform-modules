mock_provider "keycloak" {}

variables {
  realm = "meu-realm"
}

run "realm_master" {
  command = plan
  variables {
    realm = "master"
  }
  expect_failures = [var.realm]
}

run "realm_com_maiuscula" {
  command = plan
  variables {
    realm = "MeuRealm"
  }
  expect_failures = [var.realm]
}

run "realm_comecando_com_hifen" {
  command = plan
  variables {
    realm = "-realm"
  }
  expect_failures = [var.realm]
}

run "display_name_so_espacos" {
  command = plan
  variables {
    display_name = "   "
  }
  expect_failures = [var.display_name]
}

run "ssl_required_none" {
  command = plan
  variables {
    ssl_required = "none"
  }
  expect_failures = [var.ssl_required]
}

run "password_policy_vazia" {
  command = plan
  variables {
    password_policy = ""
  }
  expect_failures = [var.password_policy]
}

run "sessao_em_formato_errado" {
  command = plan
  variables {
    sessions = {
      sso_session_idle_timeout = "30 minutos"
    }
  }
  expect_failures = [var.sessions]
}

run "idioma_padrao_fora_da_lista" {
  command = plan
  variables {
    internationalization = {
      supported_locales = ["en"]
      default_locale    = "pt-BR"
    }
  }
  expect_failures = [var.internationalization]
}

run "bloqueio_maximo_menor_que_o_incremento" {
  command = plan
  variables {
    brute_force_detection = {
      wait_increment_seconds   = 600
      max_failure_wait_seconds = 60
    }
  }
  expect_failures = [var.brute_force_detection]
}
