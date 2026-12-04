resource "keycloak_realm" "this" {
  realm                 = var.realm
  display_name          = var.display_name
  enabled               = var.enabled
  organizations_enabled = var.organizations_enabled
  attributes            = var.attributes

  terraform_deletion_protection = var.deletion_protection

  ssl_required = var.ssl_required

  registration_allowed     = var.login.registration_allowed
  reset_password_allowed   = var.login.reset_password_allowed
  remember_me              = var.login.remember_me
  verify_email             = var.login.verify_email
  login_with_email_allowed = var.login.login_with_email_allowed
  # O Keycloak exige false aqui quando o login por e-mail está ligado.
  duplicate_emails_allowed = false

  password_policy = var.password_policy

  sso_session_idle_timeout = var.sessions.sso_session_idle_timeout
  sso_session_max_lifespan = var.sessions.sso_session_max_lifespan
  access_token_lifespan    = var.sessions.access_token_lifespan

  login_theme   = var.themes.login
  account_theme = var.themes.account
  email_theme   = var.themes.email

  dynamic "internationalization" {
    for_each = var.internationalization == null ? [] : [var.internationalization]

    content {
      supported_locales = internationalization.value.supported_locales
      default_locale    = internationalization.value.default_locale
    }
  }

  dynamic "security_defenses" {
    for_each = var.brute_force_detection == null ? [] : [var.brute_force_detection]

    content {
      brute_force_detection {
        max_login_failures         = security_defenses.value.max_login_failures
        wait_increment_seconds     = security_defenses.value.wait_increment_seconds
        max_failure_wait_seconds   = security_defenses.value.max_failure_wait_seconds
        failure_reset_time_seconds = security_defenses.value.failure_reset_time_seconds
        permanent_lockout          = security_defenses.value.permanent_lockout
      }
    }
  }
}
