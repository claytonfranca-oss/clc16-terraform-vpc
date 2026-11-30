output "vpc_id" {
  description = "ID da VPC"
  value       = aws_vpc.clc_vpc.id
}

output "public_subnet_ids" {
  description = "IDs das subnets publicas"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs das subnets privadas"
  value       = aws_subnet.private[*].id
}

output "internet_gateway_id" {
  description = "ID do Internet Gateway"
  value       = aws_internet_gateway.igw.id
}

output "nat_gateway_ids" {
  description = "IDs dos NAT Gateways"
  value       = aws_nat_gateway.nat[*].id
}

output "logs_bucket_name" {
  description = "Bucket S3 dos VPC Flow Logs"
  value       = aws_s3_bucket.logs.bucket
}
