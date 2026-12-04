variable "keycloak_url" {
  description = "URL base do Keycloak (sem /auth no Keycloak 17 em diante)."
  type        = string
  default     = "https://keycloak.example.com"
  nullable    = false
}

variable "client_id" {
  description = "Client do realm master usado pelo Terraform."
  type        = string
  default     = "terraform"
  nullable    = false
}

variable "client_secret" {
  description = "Secret do client usado pelo Terraform (passe por TF_VAR_client_secret)."
  type        = string
  sensitive   = true
  nullable    = false
}
