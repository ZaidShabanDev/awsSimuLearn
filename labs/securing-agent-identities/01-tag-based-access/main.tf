data "aws_caller_identity" "current" {}

locals {
  account_id    = data.aws_caller_identity.current.account_id
  directory_arn = "arn:aws:bedrock-agentcore:${var.region}:${local.account_id}:workload-identity-directory/default"
}

resource "aws_bedrockagentcore_workload_identity" "treasury" {
  name = "${var.prefix}-treasury-agent"
  tags = { team = "treasury" }
}

resource "aws_bedrockagentcore_workload_identity" "payments" {
  name = "${var.prefix}-payments-agent"
  tags = { team = "payments" }
}

resource "aws_bedrockagentcore_workload_identity" "reporting" {
  name = "${var.prefix}-reporting-agent"
}

resource "aws_iam_role" "treasury_caller" {
  name                  = "${var.prefix}-treasury-caller"
  force_detach_policies = true

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { AWS = "arn:aws:iam::${local.account_id}:root" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "treasury_caller_tokens" {
  name = "workload-token-access"
  role = aws_iam_role.treasury_caller.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "MintWorkloadTokens"
      Effect = "Allow"
      Action = [
        "bedrock-agentcore:GetWorkloadAccessToken",
        "bedrock-agentcore:GetWorkloadAccessTokenForJWT",
        "bedrock-agentcore:GetWorkloadAccessTokenForUserId",
      ]
      Resource = "*"
    }]
  })
}
