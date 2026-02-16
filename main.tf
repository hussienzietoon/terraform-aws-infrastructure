provider "aws" {
  region = var.region
}

terraform {
  backend "s3" {
    bucket         = "terraform-state-hussein"   
    key            = "terraform/website.tfstate" 
    region         = "eu-north-1"
    encrypt        = true
    use_lockfile = true
  }
}

# IAM Role to allow EC2 to access S3
resource "aws_iam_role" "ec2_role" {
  name = "ec2_s3_read_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_policy" "s3_read_policy" {
  name        = "s3_read_only"
  description = "Allow EC2 to read S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "arn:aws:s3:::${var.bucket_name}/*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.s3_read_policy.arn
}

# Instance Profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2_instance_profile"
  role = aws_iam_role.ec2_role.name
}

# Upload files to S3
resource "aws_s3_bucket" "website_assets" {
  bucket = var.bucket_name
  acl    = "private"
}

resource "aws_s3_object" "logo" {
  bucket       = aws_s3_bucket.website_assets.bucket
  key          = "logo.png"
  source       = "logo.png"
  content_type = "image/png"
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.website_assets.bucket
  key          = "index.html"
  source       = "index.html"
  content_type = "text/html"
}

# Security Group
resource "aws_security_group" "web_sg" {
  name        = "web_sg"
  description = "Allow HTTP and SSH"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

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

# Get default VPC
data "aws_vpc" "default" {
  default = true
}

# Launch EC2
resource "aws_instance" "web" {
  ami                    = "ami-040d60c831d02d41c" # Amazon Linux 2 AMI in eu-north-1
  instance_type          = var.instance_type
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  user_data              = templatefile("${path.module}/user_data.sh", {
    bucket_name = var.bucket_name
  })

  tags = {
    Name = "WebServer"
  }
}
