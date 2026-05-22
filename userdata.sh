#!/bin/bash
set -e

yum update -y
amazon-linux-extras enable nginx1
yum install -y nginx
systemctl enable nginx
systemctl start nginx

echo "<h1>Terraform EC2 Instance Provisioned</h1>" > /usr/share/nginx/html/index.html
