resource "aws_iam_role" "ec2_worker" {
  name = var.role_name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy" "ec2_worker" {
  name = "video-processing-policy"
  role = aws_iam_role.ec2_worker.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${var.s3_bucket_arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ]
        Resource = var.sqs_queue_arn
      },
      {
        Effect = "Allow"
        Action = "rekognition:DetectFaces"
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem",
          "dynamodb:UpdateItem"
        ]
        Resource = var.dynamodb_table_arn
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_worker" {
  name = var.role_name
  role = aws_iam_role.ec2_worker.name
}

resource "tls_private_key" "worker" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_key_pair" "worker" {
  key_name   = "${var.role_name}-key"
  public_key = tls_private_key.worker.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.worker.private_key_pem
  filename        = "${var.role_name}-key.pem"
  file_permission = "0600"
}

resource "aws_security_group" "worker" {
  name = "video-processing-worker"
  
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_launch_template" "worker" {
  name_prefix   = "video-worker-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.worker.key_name
  
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_worker.name
  }
  
  vpc_security_group_ids = [aws_security_group.worker.id]
  
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-*-amd64-server-*"]
  }
  
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}