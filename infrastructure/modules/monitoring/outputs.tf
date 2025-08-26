output "cloudwatch_log_group_eks_name" {
  description = "Name of the EKS CloudWatch log group"
  value       = aws_cloudwatch_log_group.eks_cluster.name
}

output "cloudwatch_log_group_application_name" {
  description = "Name of the application CloudWatch log group"
  value       = aws_cloudwatch_log_group.application.name
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for alerts"
  value       = aws_sns_topic.alerts.arn
}

output "cloudwatch_dashboard_url" {
  description = "URL of the CloudWatch dashboard"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home?region=${var.aws_region}#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "cloudwatch_agent_role_arn" {
  description = "ARN of the CloudWatch agent IAM role"
  value       = aws_iam_role.cloudwatch_agent.arn
}

output "cloudwatch_agent_instance_profile_name" {
  description = "Name of the CloudWatch agent instance profile"
  value       = aws_iam_instance_profile.cloudwatch_agent.name
}

output "alarm_arns" {
  description = "ARNs of all CloudWatch alarms"
  value = {
    high_cpu           = aws_cloudwatch_metric_alarm.high_cpu.arn
    high_memory        = aws_cloudwatch_metric_alarm.high_memory.arn
    application_errors = aws_cloudwatch_metric_alarm.application_errors.arn
    high_request_rate  = aws_cloudwatch_metric_alarm.high_request_rate.arn
  }
}
