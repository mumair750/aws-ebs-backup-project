variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name for tagging"
  type        = string
  default     = "ebs-backup-project"
}

variable "instance_count" {
  description = "Number of EC2 instances"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "availability_zones" {
  description = "List of AZs to use"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "volumes_per_instance" {
  description = "Number of EBS volumes per instance"
  type        = number
  default     = 1
}

variable "backup_schedule" {
  description = "Cron expression for backup schedule (every 7 days)"
  type        = string
  default     = "cron(0 0 */7 * ? *)"  # Runs at midnight every 7 days
}

variable "backup_retention_days" {
  description = "Number of days to retain snapshots"
  type        = number
  default     = 30
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "production"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Environment = "production"
    Project     = "ebs-backup-project"
    ManagedBy   = "terraform"
  }
}