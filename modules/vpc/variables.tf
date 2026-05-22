variable "name_prefix" {
  type        = string
  description = "Prefix to use for resource names."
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
  description = "Optional availability zone for the public subnet. Leave empty to use Terraform default."
  default     = ""
}

variable "enable_nat_gateway" {
  type        = bool
  description = "Enable NAT Gateway for private subnet internet access."
  default     = false
}

variable "private_subnet_cidr" {
  type        = string
  description = "CIDR block for the private subnet. Only used if enable_nat_gateway is true."
  default     = "10.0.2.0/24"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to VPC resources."
  default     = {}
}
