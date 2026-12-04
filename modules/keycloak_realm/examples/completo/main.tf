# Realm multi-tenant: Organizations ligado (um realm, várias empresas),
# HTTPS sempre, "Lembrar de mim", sessões mais curtas e tema de login próprio.

module "keycloak_realm" {
  source = "../.."

  realm                 = "meu-produto"
  display_name          = "Meu Produto"
  organizations_enabled = true
  ssl_required          = "all"

  login = {
    remember_me = true
  }

  password_policy = "length(12) and notUsername and notEmail and passwordHistory(5) and upperCase(1) and digits(1)"

  sessions = {
    sso_session_idle_timeout = "15m"
    sso_session_max_lifespan = "8h"
    access_token_lifespan    = "5m"
  }

  themes = {
    login = "keycloak.v2"
  }

  brute_force_detection = {
    max_login_failures       = 3
    max_failure_wait_seconds = 1800
  }

  attributes = {
    produto = "meu-produto"
  }
}
