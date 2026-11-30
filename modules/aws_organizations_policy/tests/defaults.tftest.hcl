mock_provider "aws" {}

variables {
  name    = "DenyLeaveOrganization"
  type    = "SERVICE_CONTROL_POLICY"
  content = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Deny\",\"Action\":\"organizations:LeaveOrganization\",\"Resource\":\"*\"}]}"
}

run "defaults" {
  command = plan

  assert {
    condition     = aws_organizations_policy.this.name == "DenyLeaveOrganization" && aws_organizations_policy.this.type == "SERVICE_CONTROL_POLICY"
    error_message = "A política deve usar o name e o type informados."
  }

  assert {
    condition     = length(aws_organizations_policy_attachment.this) == 0
    error_message = "Sem target_ids, nenhum attachment deve ser criado."
  }
}
