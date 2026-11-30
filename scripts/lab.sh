#!/usr/bin/env bash
# Executa o projeto no AWS CloudShell / terminal do AWS Academy Learner Lab.
# Uso: bash lab.sh [apply|destroy]
set -euo pipefail
ACTION="${1:-apply}"
TF_VERSION="1.9.8"
REGION="us-east-1"
REPO="https://github.com/claytonfranca-oss/clc16-terraform-vpc.git"

mkdir -p "$HOME/bin"
export PATH="$HOME/bin:$PATH"

if ! command -v terraform >/dev/null 2>&1; then
  ARCH=$(uname -m); case "$ARCH" in x86_64) ARCH=amd64;; aarch64|arm64) ARCH=arm64;; esac
  echo ">> Instalando Terraform $TF_VERSION ($ARCH)"
  curl -sSLo /tmp/tf.zip "https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_linux_${ARCH}.zip"
  python3 -m zipfile -e /tmp/tf.zip "$HOME/bin/"
  chmod +x "$HOME/bin/terraform"
fi
terraform version | sed -n 1p

if [ -d "$HOME/clc16" ]; then
  git -C "$HOME/clc16" pull -q
else
  git clone -q "$REPO" "$HOME/clc16"
fi
cd "$HOME/clc16"

## Bucket do state + Flow Logs (criado pela CLI) ##
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
BUCKET="clayton-tf-state-logs-${ACCOUNT}"
if ! aws s3api head-bucket --bucket "$BUCKET" >/dev/null 2>&1; then
  echo ">> Criando bucket $BUCKET"
  aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" >/dev/null
fi
aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true || true
aws s3api put-bucket-encryption --bucket "$BUCKET" --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}' || true
aws s3api put-bucket-versioning --bucket "$BUCKET" --versioning-configuration Status=Enabled || true
aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging \
  'TagSet=[{Key=Name,Value=clayton-tf-state-logs},{Key=Project,Value=clc16-cloud-automation},{Key=ManagedBy,Value=terraform-script}]' || true
echo ">> Bucket: $BUCKET"

terraform init -input=false -no-color -migrate-state -force-copy \
  -backend-config="bucket=${BUCKET}" > /tmp/tf-init.log && echo ">> init OK"
terraform validate -no-color

if [ "$ACTION" = "destroy" ]; then
  terraform destroy -auto-approve -input=false -no-color -var="logs_bucket_name=${BUCKET}" \
    > /tmp/tf-destroy.log 2>&1 && echo ">> DESTROY OK" || { tail -20 /tmp/tf-destroy.log; exit 1; }
  echo ">> Para apagar tambem o bucket: aws s3 rb s3://${BUCKET} --force"
  exit 0
fi

terraform apply -auto-approve -input=false -no-color -var="logs_bucket_name=${BUCKET}" \
  > /tmp/tf-apply.log 2>&1 || { tail -25 /tmp/tf-apply.log; exit 1; }
grep -E "^Apply complete" /tmp/tf-apply.log
terraform output -no-color
