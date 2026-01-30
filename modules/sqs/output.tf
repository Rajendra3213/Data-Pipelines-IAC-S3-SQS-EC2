output "queue_arn" {
  value = aws_sqs_queue.video_processing.arn
}

output "queue_url" {
  value = aws_sqs_queue.video_processing.url
}

output "dlq_arn" {
  value = aws_sqs_queue.video_processing_dlq.arn
}

output "dlq_url" {
  value = aws_sqs_queue.video_processing_dlq.url
}