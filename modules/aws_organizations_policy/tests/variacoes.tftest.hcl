mock_provider "aws" {
  mock_resource "aws_organizations_policy" {
    defaults = {
      id = "p-abcd1234"
    }
  }
}

variables {
  name = "StandardizeTags"
  type = "TAG_POLICY"
  content = jsonencode({
    tags = { Project = { tag_key = { "@@assign" = "Project" } } }
  })
}

run "attachments" {
  command = apply

  variables {
    description = "Padroniza a grafia da tag Project"
    target_ids = {
      root      = "r-ab12"
      workloads = "ou-ab12-abcdefgh"
      conta     = "111111111111"
    }
    tags = { Component = "governance" }
  }

  assert {
    condition     = toset(keys(aws_organizations_policy_attachment.this)) == toset(["root", "workloads", "conta"])
    error_message = "Cada target deve virar um attachment, com a chave informada."
  }

  assert {
    condition     = aws_organizations_policy_attachment.this["workloads"].target_id == "ou-ab12-abcdefgh"
    error_message = "O attachment deve usar o target_id informado."
  }

  assert {
    condition     = alltrue([for a in aws_organizations_policy_attachment.this : a.policy_id == "p-abcd1234"])
    error_message = "Todo attachment deve apontar para a política do módulo."
  }

  assert {
    condition     = output.id == "p-abcd1234"
    error_message = "O output id deve ser o ID da política."
  }
}
