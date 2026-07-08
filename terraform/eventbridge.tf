# EventBridge Schedule for automated backups
resource "aws_scheduler_schedule" "backup_schedule" {
  name       = "${var.project_name}-backup-schedule"
  group_name = "default"

  flexible_time_window {
    mode = "OFF"  # Required field
  }

  schedule_expression = var.backup_schedule

  target {
    arn      = aws_lambda_function.backup_lambda.arn
    role_arn = aws_iam_role.scheduler_role.arn
  }

  description = "Triggers EBS backups every 7 days"
}

# IAM Role for EventBridge Scheduler
resource "aws_iam_role" "scheduler_role" {
  name = "${var.project_name}-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "scheduler.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "scheduler_policy" {
  name = "${var.project_name}-scheduler-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["lambda:InvokeFunction"]
        Resource = [aws_lambda_function.backup_lambda.arn]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "scheduler_attach" {
  role       = aws_iam_role.scheduler_role.name
  policy_arn = aws_iam_policy.scheduler_policy.arn
}