terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region     = var.aws_region
  access_key = var.access_key
  secret_key = var.secret_key
}

module "s3" {
  source = "../modules/s3"
  
  bucket_name    = var.bucket_name
}

module "sqs" {
  source = "../modules/sqs"
  
  queue_name     = "video-processing-queue"
  s3_bucket_arn  = module.s3.bucket_arn
}

resource "aws_s3_bucket_notification" "video_upload" {
  bucket = module.s3.bucket_name
  depends_on = [module.sqs]

  queue {
    queue_arn = module.sqs.queue_arn
    events    = ["s3:ObjectCreated:*"]
    filter_prefix = "ready/"
  }
}

module "dynamodb" {
  source = "../modules/dynamodb"
  
  table_name = "video-metadata"
}

module "ec2" {
  source             = "../modules/ec2"
  s3_bucket_arn      = module.s3.bucket_arn
  sqs_queue_arn      = module.sqs.queue_arn
  dynamodb_table_arn = module.dynamodb.table_arn
}