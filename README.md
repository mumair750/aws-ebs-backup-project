# AWS EBS Automated Backup Solution

## Project Overview
This project provides an automated backup solution for AWS EBS volumes using Terraform, Lambda, and EventBridge.

## Architecture
- **EC2 Instances**: 2 instances across multiple AZs
- **EBS Volumes**: 20GB gp3 volumes attached to each instance
- **Automated Backups**: Every 7 days via EventBridge Scheduler
- **Lambda Function**: Creates and manages snapshots
- **IAM Roles**: Proper permissions for backup operations
- **Retention Policy**: 30-day snapshot retention

## Prerequisites
- Terraform >= 1.0
- AWS CLI configured
- Python 3.9+
- AWS account with appropriate permissions

## Installation

1. **Clone the repository**
```bash
git clone https://github.com/mumair750/aws-ebs-backup-project
cd aws-ebs-backup-project