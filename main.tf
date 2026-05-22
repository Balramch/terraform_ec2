locals {
  common_tags = merge(
    {
      Environment = var.environment
      Project     = var.project
      Name        = var.name_prefix
    },
    var.tags,
  )
}

module "vpc" {
  source               = "./modules/vpc"
  name_prefix          = var.name_prefix
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidr   = var.public_subnet_cidr
  availability_zone    = var.availability_zone
  enable_nat_gateway   = var.enable_nat_gateway
  private_subnet_cidr  = var.private_subnet_cidr
  tags                 = local.common_tags
}

module "security_group" {
  source      = "./modules/security_group"
  name_prefix = var.name_prefix
  vpc_id      = module.vpc.vpc_id
  ssh_cidr    = var.ssh_cidr
  tags        = local.common_tags
}

module "keypair" {
  source          = "./modules/keypair"
  key_name        = var.key_pair_name
  public_key_path = var.public_key_path
  create_key_pair = var.create_key_pair
}

module "ec2" {
  source            = "./modules/instance"
  name_prefix       = var.name_prefix
  instance_type     = var.instance_type
  ami_id            = var.ami_id
  subnet_id         = module.vpc.public_subnet_id
  security_group_id = module.security_group.security_group_id
  key_name          = var.key_pair_name
  user_data_file    = var.user_data_file
  root_volume_size  = var.root_volume_size
  root_volume_type  = var.root_volume_type
  tags              = local.common_tags
}
