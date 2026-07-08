# Outputs for the infrastructure

output "instance_ids" {
  description = "IDs of created EC2 instances"
  value       = aws_instance.backup_instances[*].id
}

output "instance_public_ips" {
  description = "Public IPs of EC2 instances"
  value       = aws_instance.backup_instances[*].public_ip
}

output "instance_private_ips" {
  description = "Private IPs of EC2 instances"
  value       = aws_instance.backup_instances[*].private_ip
}

output "volume_ids" {
  description = "IDs of created EBS volumes"
  value       = aws_ebs_volume.backup_volumes[*].id
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.backup_lambda.function_name
}

output "lambda_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.backup_lambda.arn
}

output "eventbridge_schedule_name" {
  description = "Name of the EventBridge schedule"
  value       = aws_scheduler_schedule.backup_schedule.name
}

output "security_group_id" {
  description = "ID of the security group"
  value       = aws_security_group.backup_sg.id
}

output "iam_role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.backup_role.name
}