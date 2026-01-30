resource "aws_sqs_queue" "video_processing_dlq" {
  name = "${var.queue_name}-dlq"
}

resource "aws_sqs_queue" "video_processing" {
  name                       = var.queue_name
  visibility_timeout_seconds = 300
  message_retention_seconds  = 1209600
  
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.video_processing_dlq.arn
    maxReceiveCount     = 3
  })
}

resource "aws_sqs_queue_policy" "video_processing" {
  queue_url = aws_sqs_queue.video_processing.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid = "AllowS3Publish"
      Effect = "Allow"
      Principal = { Service = "s3.amazonaws.com" }
      Action = "sqs:SendMessage"
      Resource = aws_sqs_queue.video_processing.arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = var.s3_bucket_arn
        }
      }
    }]
  })
}