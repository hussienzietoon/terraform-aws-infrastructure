#!/bin/bash
yum update -y
amazon-linux-extras enable nginx1
yum install -y nginx aws-cli
systemctl start nginx
systemctl enable nginx

mkdir -p /usr/share/nginx/html
aws s3 cp s3://${bucket_name}/index.html /usr/share/nginx/html/index.html
aws s3 cp s3://${bucket_name}/logo.png /usr/share/nginx/html/logo.png
