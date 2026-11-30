#!/usr/bin/env bash
# Executa o projeto no terminal do AWS Academy Learner Lab.
# Uso: bash lab.sh [apply|destroy]
set -euo pipefail
ACTION="${1:-apply}"
TF_VERSION="1.9.8"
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
terraform version | head -1

if [ -d "$HOME/clc16" ]; then
  git -C "$HOME/clc16" pull -q
else
  git clone -q "$REPO" "$HOME/clc16"
fi
cd "$HOME/clc16"

terraform init -input=false -no-color > /tmp/tf-init.log && echo ">> init OK"
terraform validate -no-color

if [ "$ACTION" = "destroy" ]; then
  terraform destroy -auto-approve -input=false -no-color > /tmp/tf-destroy.log 2>&1 \
    && echo ">> DESTROY OK" || { tail -20 /tmp/tf-destroy.log; exit 1; }
  exit 0
fi

terraform apply -auto-approve -input=false -no-color > /tmp/tf-apply.log 2>&1 \
  || { tail -25 /tmp/tf-apply.log; exit 1; }
grep -E "^Apply complete" /tmp/tf-apply.log
terraform output -no-color
