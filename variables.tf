variable "region" {
  type        = string
  description = "AWS region for provisioning resources."
  default     = "eu-central-1"
}

variable "aws_profile" {
  type        = string
  description = "AWS CLI profile name used for authentication."
  default     = "genesys"
}

variable "environment" {
  type        = string
  description = "Deployment environment tag."
  default     = "dev"
}

variable "project" {
  type        = string
  description = "Project name tag."
  default     = "terraform-ec2"
}

variable "name_prefix" {
  type        = string
  description = "Prefix for resource names."
  default     = "terraform-ec2"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC."
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type        = string
  description = "CIDR block for the public subnet."
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  type        = string
  description = "Optional availability zone for the public subnet. Leave blank to allow AWS selection."
  default     = ""
}
variable "enable_nat_gateway" {
  type        = bool
  description = "Enable NAT Gateway for private subnet to access the internet."
  default     = false
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR block for the private subnet. Only used if enable_nat_gateway is true."
  default     = "10.0.2.0/24"
}
variable "instance_type" {
  type        = string
  description = "EC2 instance type."
  default     = "t3.micro"
}

variable "ami_id" {
  type        = string
  description = "Optional AMI ID. If empty, Terraform will use the latest Amazon Linux 2 AMI."
  default     = ""
}

variable "key_pair_name" {
  type        = string
  description = "EC2 key pair name used for SSH access."
  default     = "terraform-ec2-key"
}

variable "public_key_path" {
  type        = string
  description = "Local path to the SSH public key used to create or reuse the AWS key pair."
  default     = ""
}

variable "create_key_pair" {
  type        = bool
  description = "Whether to create a new AWS key pair from the provided public key."
  default     = false
}

variable "ssh_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access."
  default     = "your-ip-address/32"
}

variable "user_data_file" {
  type        = string
  description = "Path to the EC2 userdata shell script."
  default     = "userdata.sh"
}

variable "root_volume_size" {
  type        = number
  description = "Root volume size in GB."
  default     = 8
}

variable "root_volume_type" {
  type        = string
  description = "Root volume type."
  default     = "gp3"
}

variable "tags" {
  type        = map(string)
  description = "Additional tags applied to all resources."
  default     = {}
}
