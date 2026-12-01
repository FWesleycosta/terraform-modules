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

variable "name" {
  description = "Nome da role de exemplo."
  type        = string
  default     = "exemplo-minha-app"
  nullable    = false
}

variable "oidc_provider_arn" {
  description = "ARN do IAM OIDC Provider do cluster (ex.: output arn do módulo aws_iam_openid_connect_provider)."
  type        = string
  default     = "arn:aws:iam::123456789012:oidc-provider/oidc.exemplo.com"
  nullable    = false
}

variable "issuer_host" {
  description = "URL do issuer sem https:// (ex.: output issuer_host do módulo aws_iam_openid_connect_provider)."
  type        = string
  default     = "oidc.exemplo.com"
  nullable    = false
}

variable "subject" {
  description = "Campo sub aceito na trust policy (ServiceAccount do Kubernetes)."
  type        = string
  default     = "system:serviceaccount:exemplo:minha-app"
  nullable    = false
}

variable "bucket" {
  description = "Bucket lido pela policy inline de exemplo."
  type        = string
  default     = "exemplo-dados"
  nullable    = false
}

variable "tags" {
  description = "Tags aplicadas à role."
  type        = map(string)
  default = {
    Environment = "exemplo"
  }
  nullable = false
}
