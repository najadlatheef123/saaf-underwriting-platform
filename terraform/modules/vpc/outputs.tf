output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_arn" {
  description = "ARN of the VPC."
  value       = aws_vpc.this.arn
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "internet_gateway_id" {
  description = "ID of the internet gateway."
  value       = aws_internet_gateway.this.id
}

output "availability_zones" {
  description = "Availability zones used by this VPC."
  value       = var.availability_zones
}

output "public_subnet_ids" {
  description = "IDs of public subnets, ordered by availability zone."
  value       = [for az in var.availability_zones : aws_subnet.public[az].id]
}

output "private_app_subnet_ids" {
  description = "IDs of private application subnets, ordered by availability zone."
  value       = [for az in var.availability_zones : aws_subnet.private_app[az].id]
}

output "private_db_subnet_ids" {
  description = "IDs of private database subnets, ordered by availability zone."
  value       = [for az in var.availability_zones : aws_subnet.private_db[az].id]
}

output "public_subnet_arns" {
  description = "ARNs of public subnets, keyed by availability zone."
  value       = { for az, subnet in aws_subnet.public : az => subnet.arn }
}

output "private_app_subnet_arns" {
  description = "ARNs of private application subnets, keyed by availability zone."
  value       = { for az, subnet in aws_subnet.private_app : az => subnet.arn }
}

output "private_db_subnet_arns" {
  description = "ARNs of private database subnets, keyed by availability zone."
  value       = { for az, subnet in aws_subnet.private_db : az => subnet.arn }
}

output "public_route_table_id" {
  description = "ID of the public route table."
  value       = aws_route_table.public.id
}

output "private_app_route_table_ids" {
  description = "IDs of private application route tables. Single ID when single_nat_gateway is true; one per AZ otherwise."
  value = var.single_nat_gateway ? [aws_route_table.private_app["shared"].id] : [
    for az in var.availability_zones : aws_route_table.private_app[az].id
  ]
}

output "private_db_route_table_id" {
  description = "ID of the private database route table."
  value       = aws_route_table.private_db.id
}

output "route_table_ids" {
  description = "All route table IDs created by this module."
  value = concat(
    [aws_route_table.public.id],
    values(aws_route_table.private_app)[*].id,
    [aws_route_table.private_db.id],
  )
}

output "nat_gateway_ids" {
  description = "IDs of NAT gateways."
  value       = aws_nat_gateway.this[*].id
}

output "nat_gateway_public_ips" {
  description = "Public IP addresses of NAT gateways."
  value       = aws_eip.nat[*].public_ip
}
