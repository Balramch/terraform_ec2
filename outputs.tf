output "instance_id" {
  value = module.ec2.instance_id
}

output "instance_public_ip" {
  value = module.ec2.public_ip
}

output "instance_private_ip" {
  value = module.ec2.private_ip
}

output "instance_public_dns" {
  value = module.ec2.public_dns
}

output "security_group_id" {
  value = module.security_group.security_group_id
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_id" {
  value = module.vpc.public_subnet_id
}

output "key_pair_name" {
  value = module.keypair.key_pair_name
}
