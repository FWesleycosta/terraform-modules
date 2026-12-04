mock_provider "keycloak" {}

variables {
  realm = "meu-realm"
}

run "multi_tenant_com_organizations" {
  command = plan
  variables {
    display_name          = "Meu Produto"
    organizations_enabled = true
    ssl_required          = "all"
  }

  assert {
    condition     = keycloak_realm.this.organizations_enabled == true
    error_message = "organizations_enabled = true deve chegar ao realm."
  }

  assert {
    condition     = keycloak_realm.this.display_name == "Meu Produto" && keycloak_realm.this.ssl_required == "all"
    error_message = "display_name e ssl_required devem chegar ao realm."
  }
}

run "login_personalizado" {
  command = plan
  variables {
    login = {
      reset_password_allowed = true
      remember_me            = true
    }
  }

  assert {
    condition     = keycloak_realm.this.reset_password_allowed == true && keycloak_realm.this.remember_me == true
    error_message = "As opções informadas em login devem chegar ao realm."
  }

  assert {
    condition     = keycloak_realm.this.registration_allowed == false && keycloak_realm.this.login_with_email_allowed == true
    error_message = "As opções não informadas em login devem manter o padrão."
  }
}

run "sem_brute_force_sem_idiomas_sem_politica" {
  command = plan
  variables {
    brute_force_detection = null
    internationalization  = null
    password_policy       = null
  }

  assert {
    condition     = length(keycloak_realm.this.security_defenses) == 0
    error_message = "Com brute_force_detection = null, o bloco security_defenses não deve existir."
  }

  assert {
    condition     = length(keycloak_realm.this.internationalization) == 0
    error_message = "Com internationalization = null, o bloco internationalization não deve existir."
  }

  assert {
    condition     = keycloak_realm.this.password_policy == null
    error_message = "Com password_policy = null, o realm deve ficar sem política."
  }
}

run "temas_e_tempos" {
  command = plan
  variables {
    themes = {
      login = "keycloak.v2"
    }
    sessions = {
      access_token_lifespan = "15m"
    }
  }

  assert {
    condition     = keycloak_realm.this.login_theme == "keycloak.v2" && keycloak_realm.this.account_theme == null
    error_message = "Só o tema informado deve ser aplicado."
  }

  assert {
    condition     = keycloak_realm.this.access_token_lifespan == "15m" && keycloak_realm.this.sso_session_idle_timeout == "30m"
    error_message = "Só o tempo informado deve mudar; os outros mantêm o padrão."
  }
}

run "sem_protecao_contra_destroy" {
  command = plan
  variables {
    deletion_protection = false
  }

  assert {
    condition     = keycloak_realm.this.terraform_deletion_protection == false
    error_message = "deletion_protection = false deve chegar ao realm."
  }
}
