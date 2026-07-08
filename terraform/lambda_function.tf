# Lambda function for backup automation
resource "aws_lambda_function" "backup_lambda" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "${var.project_name}-backup-lambda"
  role            = aws_iam_role.lambda_role.arn
  handler         = "backup.lambda_handler"
  runtime         = "python3.9"
  timeout         = 300
  memory_size     = 128

  environment {
    variables = {
      RETENTION_DAYS = tostring(var.backup_retention_days)
      PROJECT_NAME   = var.project_name
    }
  }

  tags = {
    Name        = "${var.project_name}-backup-lambda"
    Environment = var.environment
  }
}

# Archive the lambda code
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "../scripts/backup.py"
  output_path = "../scripts/backup.zip"
}

# IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Lambda policy attachments
resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_ec2" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.backup_policy.arn
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.backup_lambda.function_name}"
  retention_in_days = 14
}