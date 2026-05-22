output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_id" {
  value = aws_subnet.public.id
}

output "public_subnet_cidr" {
  value = aws_subnet.public.cidr_block
}

output "private_subnet_id" {
  value = var.enable_nat_gateway ? aws_subnet.private[0].id : null
}

output "private_subnet_cidr" {
  value = var.enable_nat_gateway ? aws_subnet.private[0].cidr_block : null
}

output "nat_gateway_id" {
  value = var.enable_nat_gateway ? aws_nat_gateway.this[0].id : null
}

output "nat_gateway_ip" {
  value = var.enable_nat_gateway ? aws_eip.nat[0].public_ip : null
}
