# SCP que impede contas membro de sair da Organization, ainda sem attachment.

module "aws_organizations_policy" {
  source = "../.."

  name        = var.name
  description = "Impede que contas membro saiam da Organization"
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.deny_leave.minified_json

  tags = var.tags
}
