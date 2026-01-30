variable "queue_name" {
  description = "SQS queue name"
  type        = string
  default     = "video-processing-queue"
}

variable "s3_bucket_arn" {
  description = "S3 bucket ARN for queue policy"
  type        = string
}