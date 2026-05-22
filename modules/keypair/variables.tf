variable "key_name" {
  type        = string
  description = "Name of the EC2 key pair."
  default     = "terraform-ec2-key-new"
}

variable "public_key_path" {
  type        = string
  description = "Path to the public SSH key file used to create the AWS key pair."
  default     = ""
}

variable "create_key_pair" {
  type        = bool
  description = "Whether to create the key pair from the provided public key path."
  default     = false
}
