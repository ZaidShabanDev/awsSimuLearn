output "treasury_caller_role_arn" {
  value = aws_iam_role.treasury_caller.arn
}

output "workload_identity_directory_arn" {
  value = local.directory_arn
}

output "workload_identity_arns" {
  value = {
    for wi in [
      aws_bedrockagentcore_workload_identity.treasury,
      aws_bedrockagentcore_workload_identity.payments,
      aws_bedrockagentcore_workload_identity.reporting,
    ] : wi.name => "${local.directory_arn}/workload-identity/${wi.name}"
  }
}

output "aws_config_profile" {
  description = "Add this to %USERPROFILE%\\.aws\\config to act as the treasury caller"
  value       = <<-EOT
    [profile lab01-treasury]
    role_arn = ${aws_iam_role.treasury_caller.arn}
    source_profile = ${var.aws_profile}
    region = ${var.region}
  EOT
}
