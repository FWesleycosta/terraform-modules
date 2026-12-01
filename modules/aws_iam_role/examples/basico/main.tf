# Role de execução de uma Lambda, só com uma policy gerenciada pela AWS.

module "aws_iam_role" {
  source = "../.."

  name               = var.name
  assume_role_policy = data.aws_iam_policy_document.trust.json

  managed_policy_arns = ["arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"]
}
