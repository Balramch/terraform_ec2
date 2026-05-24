variable "name_prefix" {
  type        = string
  description = "Prefix for EC2 instance resources."
  default     = "terraform-ec2"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type."
  default     = "t3.micro"
}

variable "ami_id" {
  type        = string
  description = "Optional AMI ID to override the default Amazon Linux 2 AMI."
  default     = ""
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID for the EC2 instance."
}

variable "security_group_id" {
  type        = string
  description = "Security group ID attached to the EC2 instance."
}

variable "key_name" {
  type        = string
  description = "Key pair name for EC2 instance SSH access."
  default     = "terraform-ec2-key"
}

variable "user_data_file" {
  type        = string
  description = "Path to the cloud-init/userdata script file."
  default     = "userdata.sh"
}

variable "root_volume_size" {
  type        = number
  description = "Root block device size in GB."
  default     = 8
}

variable "root_volume_type" {
  type        = string
  description = "Root block device volume type."
  default     = "gp3"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to the EC2 instance."
  default     = {}
}
