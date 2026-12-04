# Realm com os padrões do módulo: HTTPS fora da rede privada, força bruta
# ligada, política de senha, pt-BR e proteção contra destroy.

module "keycloak_realm" {
  source = "../.."

  realm        = "minha-app"
  display_name = "Minha App"
}
