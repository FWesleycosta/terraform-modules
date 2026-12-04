mock_provider "keycloak" {}

variables {
  realm = "meu-realm"
}

run "defaults" {
  command = plan

  assert {
    condition     = keycloak_realm.this.realm == "meu-realm"
    error_message = "O realm deve usar exatamente o nome informado."
  }

  assert {
    condition     = keycloak_realm.this.enabled == true
    error_message = "O realm deve nascer ligado."
  }

  assert {
    condition     = keycloak_realm.this.organizations_enabled == false
    error_message = "organizations_enabled deve ser false por padrão, igual ao provider."
  }

  assert {
    condition     = keycloak_realm.this.ssl_required == "external"
    error_message = "ssl_required deve ser external por padrão."
  }

  assert {
    condition     = keycloak_realm.this.terraform_deletion_protection == true
    error_message = "A proteção contra destroy deve vir ligada por padrão."
  }

  assert {
    condition     = keycloak_realm.this.registration_allowed == false && keycloak_realm.this.reset_password_allowed == false
    error_message = "Cadastro aberto e reset de senha devem vir desligados por padrão."
  }

  assert {
    condition     = keycloak_realm.this.login_with_email_allowed == true && keycloak_realm.this.duplicate_emails_allowed == false
    error_message = "Login por e-mail deve vir ligado, com e-mails duplicados proibidos."
  }

  assert {
    condition     = keycloak_realm.this.password_policy == "length(12) and notUsername and notEmail and passwordHistory(3)"
    error_message = "A política de senha padrão deve ser a do módulo."
  }

  assert {
    condition     = keycloak_realm.this.sso_session_idle_timeout == "30m" && keycloak_realm.this.sso_session_max_lifespan == "10h" && keycloak_realm.this.access_token_lifespan == "5m"
    error_message = "Os tempos de sessão padrão devem ser os do Keycloak (30m, 10h, 5m)."
  }

  assert {
    condition     = keycloak_realm.this.internationalization[0].default_locale == "pt-BR"
    error_message = "O idioma padrão deve ser pt-BR."
  }

  assert {
    condition     = keycloak_realm.this.security_defenses[0].brute_force_detection[0].max_login_failures == 5
    error_message = "A proteção contra força bruta deve vir ligada, com 5 erros antes do bloqueio."
  }
}
