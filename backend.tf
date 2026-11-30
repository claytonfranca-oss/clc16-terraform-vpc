## State remoto no S3 (mesmo padrao do repositorio da disciplina).
## O nome do bucket e passado no init: terraform init -backend-config="bucket=<nome>"
terraform {
  backend "s3" {
    key    = "clc16/network/terraform.tfstate"
    region = "us-east-1"
  }
}
