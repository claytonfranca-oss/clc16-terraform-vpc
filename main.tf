## ---------- VPC ---------- ##
resource "aws_vpc" "clc_vpc" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.vpc_name}_${var.env}"
  }
}

## Flow Logs da VPC enviados para o bucket S3 (correcao Checkov CKV2_AWS_11) ##
resource "aws_flow_log" "vpc" {
  log_destination      = "arn:aws:s3:::${var.logs_bucket_name}"
  log_destination_type = "s3"
  traffic_type         = "ALL"
  vpc_id               = aws_vpc.clc_vpc.id

  tags = {
    Name = "${var.vpc_name}-flow-log"
  }
}

## Security group default sem regras (correcao Checkov CKV2_AWS_12) ##
resource "aws_default_security_group" "default" {
  vpc_id = aws_vpc.clc_vpc.id

  tags = {
    Name = "${var.vpc_name}-default-sg"
  }
}

## ---------- Subnets ---------- ##
resource "aws_subnet" "public" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.vpc_name}-public-${substr(var.azs[count.index], -2, 2)}"
    Tier = "public"
  }
}

resource "aws_subnet" "private" {
  count             = length(var.azs)
  vpc_id            = aws_vpc.clc_vpc.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.vpc_name}-private-${substr(var.azs[count.index], -2, 2)}"
    Tier = "private"
  }
}

## ---------- Internet Gateway + rota publica ---------- ##
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.clc_vpc.id

  tags = {
    Name = "${var.vpc_name}-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.clc_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.vpc_name}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

## ---------- NAT Gateway por AZ (alta disponibilidade) ---------- ##
resource "aws_eip" "nat" {
  count  = length(var.azs)
  domain = "vpc"

  tags = {
    Name = "${var.vpc_name}-eip-nat-${substr(var.azs[count.index], -2, 2)}"
  }
}

resource "aws_nat_gateway" "nat" {
  count         = length(var.azs)
  allocation_id = aws_eip.nat[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  tags = {
    Name = "${var.vpc_name}-nat-${substr(var.azs[count.index], -2, 2)}"
  }

  depends_on = [aws_internet_gateway.igw]
}

## Uma tabela de rota privada por AZ apontando para o NAT da mesma AZ ##
resource "aws_route_table" "private" {
  count  = length(var.azs)
  vpc_id = aws_vpc.clc_vpc.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat[count.index].id
  }

  tags = {
    Name = "${var.vpc_name}-private-rt-${substr(var.azs[count.index], -2, 2)}"
  }
}

resource "aws_route_table_association" "private" {
  count          = length(var.azs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}
