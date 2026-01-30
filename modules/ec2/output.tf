output "launch_template_id" {
  value = aws_launch_template.worker.id
}

output "security_group_id" {
  value = aws_security_group.worker.id
}

output "key_pair_name" {
  value = aws_key_pair.worker.key_name
}

output "private_key_filename" {
  value = local_file.private_key.filename
}