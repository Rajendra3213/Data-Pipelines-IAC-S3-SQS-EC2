output "bucket_name" {
  value = module.s3.bucket_name
}

output "queue_url" {
  value = module.sqs.queue_url
}

output "launch_template_id" {
  value = module.ec2.launch_template_id
}

output "dynamodb_table_name" {
  value = module.dynamodb.table_name
}

output "key_pair_name" {
  value = module.ec2.key_pair_name
}

output "private_key_file" {
  value = module.ec2.private_key_filename
}