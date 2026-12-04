# Login por client credentials num client confidencial do realm master
# com o papel admin (service account).
provider "keycloak" {
  url           = var.keycloak_url
  client_id     = var.client_id
  client_secret = var.client_secret
}
