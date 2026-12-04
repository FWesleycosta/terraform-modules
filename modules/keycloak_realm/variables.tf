variable "realm" {
  description = "Nome do realm, único no Keycloak e usado nas URLs (/realms/<nome>). De 1 a 36 caracteres: minúsculas, números, - e _, começando por letra ou número. O realm master não é aceito."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9_-]{0,35}$", var.realm)) && var.realm != "master"
    error_message = "realm deve ter de 1 a 36 caracteres (minúsculas, números, - e _, começando por letra ou número) e não pode ser master."
  }
}

variable "display_name" {
  description = "Nome mostrado na tela de login e no console. Com null, o Keycloak mostra o nome do realm."
  type        = string
  default     = null

  validation {
    # try: na 1.11 o || não faz curto-circuito e length(null) falharia.
    condition     = var.display_name == null || try(length(trimspace(var.display_name)) >= 1 && length(var.display_name) <= 255, false)
    error_message = "display_name deve ter de 1 a 255 caracteres e não pode ser só espaços."
  }
}

variable "enabled" {
  description = "Com false, usuários e clients não conseguem acessar o realm."
  type        = bool
  default     = true
  nullable    = false
}

variable "organizations_enabled" {
  description = "Liga o suporte a Organizations (multi-tenant num realm só: cada organization agrupa usuários e pode ir no token)."
  type        = bool
  default     = false
  nullable    = false
}

variable "ssl_required" {
  description = "Quando o Keycloak exige HTTPS: external (só para IPs fora da rede privada) ou all (sempre). O valor none não é aceito."
  type        = string
  default     = "external"
  nullable    = false

  validation {
    condition     = contains(["external", "all"], var.ssl_required)
    error_message = "ssl_required deve ser external ou all."
  }
}

variable "login" {
  description = <<-EOT
    Opções da tela de login:
    - registration_allowed: mostra o link de cadastro aberto (padrão false);
    - reset_password_allowed: mostra "Esqueci minha senha" (padrão false; precisa de SMTP configurado no realm);
    - remember_me: mostra "Lembrar de mim" (padrão false);
    - verify_email: exige confirmar o e-mail (padrão false; precisa de SMTP);
    - login_with_email_allowed: aceita o e-mail no lugar do usuário (padrão true; e-mails duplicados ficam proibidos).
  EOT
  type = object({
    registration_allowed     = optional(bool, false)
    reset_password_allowed   = optional(bool, false)
    remember_me              = optional(bool, false)
    verify_email             = optional(bool, false)
    login_with_email_allowed = optional(bool, true)
  })
  default  = {}
  nullable = false
}

variable "password_policy" {
  description = "Política de senha no formato do Keycloak (ex.: length(12) and notUsername). Com null, sem política."
  type        = string
  default     = "length(12) and notUsername and notEmail and passwordHistory(3)"

  validation {
    condition     = var.password_policy == null || try(length(trimspace(var.password_policy)) > 0, false)
    error_message = "password_policy não pode ser vazia; use null para ficar sem política."
  }
}

variable "sessions" {
  description = <<-EOT
    Tempos de sessão e token, no formato de duração do Go (ex.: 30m, 10h, 1h30m). Os padrões são os do Keycloak:
    - sso_session_idle_timeout: sessão parada expira (padrão 30m);
    - sso_session_max_lifespan: sessão expira mesmo em uso (padrão 10h);
    - access_token_lifespan: validade do access token (padrão 5m).
  EOT
  type = object({
    sso_session_idle_timeout = optional(string, "30m")
    sso_session_max_lifespan = optional(string, "10h")
    access_token_lifespan    = optional(string, "5m")
  })
  default  = {}
  nullable = false

  validation {
    condition = alltrue([
      for v in values(var.sessions) : can(regex("^([0-9]+h)?([0-9]+m)?([0-9]+s)?$", v)) && v != ""
    ])
    error_message = "Os tempos de sessions devem estar no formato de duração do Go, com h, m e s (ex.: 30m, 10h, 1h30m)."
  }
}

variable "internationalization" {
  description = "Idiomas da tela de login e dos e-mails. default_locale precisa estar em supported_locales. Com null, sem internacionalização (só inglês)."
  type = object({
    supported_locales = set(string)
    default_locale    = string
  })
  default = {
    supported_locales = ["pt-BR", "en"]
    default_locale    = "pt-BR"
  }

  validation {
    condition     = var.internationalization == null || try(contains(var.internationalization.supported_locales, var.internationalization.default_locale), false)
    error_message = "internationalization.default_locale precisa estar em supported_locales."
  }
}

variable "themes" {
  description = "Temas do realm (login, account, email). Com null em cada um, fica o tema padrão do Keycloak."
  type = object({
    login   = optional(string)
    account = optional(string)
    email   = optional(string)
  })
  default  = {}
  nullable = false
}

variable "brute_force_detection" {
  description = <<-EOT
    Bloqueio temporário depois de várias senhas erradas. Com null, desligado. Padrões:
    - max_login_failures: erros antes do bloqueio (5);
    - wait_increment_seconds: duração de cada bloqueio, que cresce a cada novo bloqueio (60);
    - max_failure_wait_seconds: teto do bloqueio (900);
    - failure_reset_time_seconds: quando a contagem de erros zera (43200, 12 h);
    - permanent_lockout: bloqueia de vez em vez de esperar (false).
  EOT
  type = object({
    max_login_failures         = optional(number, 5)
    wait_increment_seconds     = optional(number, 60)
    max_failure_wait_seconds   = optional(number, 900)
    failure_reset_time_seconds = optional(number, 43200)
    permanent_lockout          = optional(bool, false)
  })
  default = {}

  validation {
    condition = var.brute_force_detection == null || try(
      var.brute_force_detection.max_login_failures >= 1 &&
      var.brute_force_detection.wait_increment_seconds >= 1 &&
      var.brute_force_detection.max_failure_wait_seconds >= var.brute_force_detection.wait_increment_seconds &&
      var.brute_force_detection.failure_reset_time_seconds >= 1,
      false
    )
    error_message = "brute_force_detection: os valores devem ser positivos e max_failure_wait_seconds não pode ser menor que wait_increment_seconds."
  }
}

variable "attributes" {
  description = "Atributos livres do realm (chave e valor)."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "deletion_protection" {
  description = "Com true, o Terraform se recusa a apagar o realm (e os usuários dele). Para destruir de propósito, passe false e aplique antes."
  type        = bool
  default     = true
  nullable    = false
}
