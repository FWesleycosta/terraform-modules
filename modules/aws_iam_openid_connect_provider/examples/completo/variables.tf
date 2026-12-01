variable "region" {
  description = "Região AWS do provider (o IAM é global, a região só endereça a API)."
  type        = string
  default     = "us-east-1"
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]{2}(-[a-z]+)+-[0-9]+$", var.region))
    error_message = "region deve ser um código de região AWS válido (ex.: us-east-1)."
  }
}

variable "url" {
  description = "URL do issuer OIDC de exemplo (campo iss dos tokens)."
  type        = string
  default     = "https://oidc.exemplo.com"
  nullable    = false
}

variable "thumbprint_list" {
  description = "Thumbprint SHA-1 do certificado do issuer de exemplo."
  type        = list(string)
  default     = ["9e99a48a9960b14926bb7f3b02e22da2b0ab7280"]
}

variable "subject" {
  description = "Campo sub aceito pela trust policy de exemplo (ex.: ServiceAccount do Kubernetes)."
  type        = string
  default     = "system:serviceaccount:exemplo:minha-app"
  nullable    = false
}

variable "tags" {
  description = "Tags aplicadas ao OIDC Provider."
  type        = map(string)
  default = {
    Environment = "exemplo"
  }
  nullable = false
}
