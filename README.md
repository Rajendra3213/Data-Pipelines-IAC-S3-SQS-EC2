# Video Processing Platform Infrastructure

Terraform infrastructure for automated video processing with face detection using AWS services.

## Architecture

- **S3 Bucket**: Video storage with `pre/` and `ready/` prefixes
- **SQS Queue**: Notification queue for video processing triggers
- **DynamoDB**: Metadata storage for processed videos
- **EC2 Launch Template**: Worker instances with IAM roles for processing
- **AWS Rekognition**: Face detection service

## Workflow

1. Upload videos to S3 `pre/` prefix
2. Move processable videos to `ready/` prefix (triggers SQS notification)
3. EC2 workers process videos, extract faces, store metadata in DynamoDB
4. Results stored in S3 `faces/<video>/` and `metadata/<video>.json`

## Usage

```bash
cd DATA-pipelines
cp terraform.tfvars.example terraform.tfvars
# Edit bucket_name in terraform.tfvars
terraform init
terraform apply
```

## Modules

- `modules/s3/` - S3 bucket
- `modules/sqs/` - SQS queue with S3 notification policy
- `modules/dynamodb/` - DynamoDB table for metadata
- `modules/ec2/` - IAM roles, security groups, launch template

## Outputs

- `bucket_name` - S3 bucket name
- `queue_url` - SQS queue URL
- `launch_template_id` - EC2 launch template ID
- `dynamodb_table_name` - DynamoDB table name