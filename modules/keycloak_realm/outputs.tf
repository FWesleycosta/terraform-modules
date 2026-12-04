output "id" {
  description = "ID do realm no Terraform (o nome do realm)."
  value       = keycloak_realm.this.id
}

output "realm" {
  description = "Nome do realm (o que aparece nas URLs /realms/<nome>, ex.: no issuer do OIDC)."
  value       = keycloak_realm.this.realm
}

output "internal_id" {
  description = "ID interno do realm (UUID), que não muda se o realm for renomeado. Use em realm_internal_id nos recursos do realm (clients, organizations, mappers)."
  value       = keycloak_realm.this.internal_id
}
