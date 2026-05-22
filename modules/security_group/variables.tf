variable "name_prefix" {
  type        = string
  description = "Prefix to use for security group resources."
  default     = "terraform-ec2"
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where the security group is created."
}

variable "ssh_cidr" {
  type        = string
  description = "CIDR block allowed for SSH access."
  default     = "your-ip-address/32"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to the security group."
  default     = {}
}
