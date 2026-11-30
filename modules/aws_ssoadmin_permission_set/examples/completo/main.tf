# Permission set com policies gerenciadas, policy inline e vínculo de um grupo
# com uma conta. O grupo é criado aqui só para o exemplo; os membros ficam
# fora do Terraform.

resource "aws_identitystore_group" "exemplo" {
  identity_store_id = one(data.aws_ssoadmin_instances.this.identity_store_ids)
  display_name      = "${var.name}-grupo"
  description       = "Grupo do exemplo completo do módulo aws_ssoadmin_permission_set"
}

module "aws_ssoadmin_permission_set" {
  source = "../.."

  instance_arn     = one(data.aws_ssoadmin_instances.this.arns)
  name             = var.name
  description      = "Leitura geral e billing, com permissão para assumir o role padrão das contas membro"
  session_duration = "PT8H"

  managed_policy_arns = [
    "arn:aws:iam::aws:policy/ReadOnlyAccess",
    "arn:aws:iam::aws:policy/job-function/Billing",
  ]

  inline_policy = data.aws_iam_policy_document.inline.json

  account_assignments = {
    grupo_conta_alvo = {
      principal_type = "GROUP"
      principal_id   = aws_identitystore_group.exemplo.group_id
      account_id     = var.account_id
    }
  }

  tags = var.tags
}
