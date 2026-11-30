variable "region" {
  description = "Regiao AWS"
  type        = string
  default     = "us-east-1"
}

variable "env" {
  description = "Ambiente"
  type        = string
  default     = "prd"
}

variable "owner" {
  description = "Responsavel pela infraestrutura"
  type        = string
  default     = "clayton-franca"
}

variable "vpc_name" {
  description = "Nome base da VPC"
  type        = string
  default     = "clayton-tf"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "172.16.0.0/16"
}

variable "azs" {
  description = "Zonas de disponibilidade usadas"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDRs das subnets publicas (uma por AZ)"
  type        = list(string)
  default     = ["172.16.1.0/24", "172.16.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs das subnets privadas (uma por AZ)"
  type        = list(string)
  default     = ["172.16.10.0/24", "172.16.20.0/24"]
}

variable "logs_bucket_name" {
  description = "Bucket S3 (ja existente) que guarda o state e recebe os VPC Flow Logs"
  type        = string
}
