# Main Terraform Configuration
# All resources are organized in separate files:
# - provider.tf  : AWS provider configuration
# - variables.tf : All variable declarations
# - ec2.tf       : EC2 instances
# - ebs.tf       : EBS volumes
# - iam.tf       : IAM roles and policies
# - eventbridge.tf : EventBridge scheduler
# - lambda_function.tf : Lambda function
# - outputs.tf   : Output values

# This file intentionally contains only comments.
# All actual resources are defined in the files listed above.