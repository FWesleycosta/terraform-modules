# Tag Policy anexada a uma OU (localizada pelo nome) e SCP de região anexada
# à root da Organization.

module "tag_policy" {
  source = "../.."

  name        = "${var.name_prefix}StandardizeTags"
  description = "Padroniza a grafia da tag Environment e os valores aceitos"
  type        = "TAG_POLICY"

  content = jsonencode({
    tags = {
      Environment = {
        tag_key   = { "@@assign" = "Environment" }
        tag_value = { "@@assign" = ["dev", "prod"] }
      }
    }
  })

  target_ids = {
    ou_alvo = data.aws_organizations_organizational_unit.alvo.id
  }

  tags = var.tags
}

module "restrict_regions" {
  source = "../.."

  name        = "${var.name_prefix}RestrictRegions"
  description = "Nega ações fora das regiões aprovadas, menos serviços globais"
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.restrict_regions.minified_json

  target_ids = {
    root = data.aws_organizations_organization.this.roots[0].id
  }

  tags = var.tags
}
