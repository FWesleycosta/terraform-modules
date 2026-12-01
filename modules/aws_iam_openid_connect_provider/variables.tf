variable "url" {
  description = "URL do issuer OIDC, igual ao campo iss dos tokens: https://, sem barra no final (ex.: https://meu-bucket.s3.us-east-1.amazonaws.com)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^https://[^/\\s]+(/\\S*[^/\\s])?$", var.url)) && length(var.url) <= 255
    error_message = "url deve começar com https://, não terminar com barra e ter no máximo 255 caracteres."
  }
}

variable "client_id_list" {
  description = "Audiences aceitas (campo aud dos tokens). Para trocar tokens por credenciais no STS, use sts.amazonaws.com."
  type        = set(string)
  default     = ["sts.amazonaws.com"]
  nullable    = false

  validation {
    condition     = length(var.client_id_list) >= 1 && length(var.client_id_list) <= 100
    error_message = "client_id_list deve ter de 1 a 100 audiences."
  }

  validation {
    condition     = alltrue([for c in var.client_id_list : length(c) >= 1 && length(c) <= 255])
    error_message = "Cada audience de client_id_list deve ter de 1 a 255 caracteres."
  }
}

variable "thumbprint_list" {
  description = "Thumbprints SHA-1 (40 caracteres hexadecimais) do certificado do issuer, até 5. Com null, a AWS valida pela cadeia de CAs conhecidas, o que basta para issuers no S3, EKS ou GitHub."
  type        = list(string)
  default     = null

  validation {
    # try: na 1.11 o || não faz curto-circuito e length(null) falharia.
    condition     = var.thumbprint_list == null || try(length(var.thumbprint_list) <= 5 && alltrue([for t in var.thumbprint_list : can(regex("^[0-9a-fA-F]{40}$", t))]), false)
    error_message = "thumbprint_list aceita até 5 thumbprints de 40 caracteres hexadecimais."
  }
}

variable "tags" {
  description = "Tags aplicadas ao OIDC Provider."
  type        = map(string)
  default     = {}
  nullable    = false
}
