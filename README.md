# CLC16 – Arquitetura de Rede Completa com Terraform (AWS)

Atividade da disciplina **Cloud Infrastructure Automation** (MBA CLC & DevOps 16), do prof. Vinícius Cavalcanti.

**Aluno:** Clayton de Jesus França

## Arquitetura

```
                       Internet
                           │
                  ┌────────┴────────┐
                  │ Internet Gateway│
                  └────────┬────────┘
   VPC 172.16.0.0/16       │  (public-rt: 0.0.0.0/0 → IGW)
 ┌─────────────────────────┼─────────────────────────┐
 │   us-east-1a            │            us-east-1c   │
 │ ┌───────────────┐       │       ┌───────────────┐ │
 │ │ public-1a     │───────┴───────│ public-1c     │ │
 │ │ 172.16.1.0/24 │               │ 172.16.2.0/24 │ │
 │ │  NAT GW 1a    │               │  NAT GW 1c    │ │
 │ └───────┬───────┘               └───────┬───────┘ │
 │ ┌───────┴───────┐               ┌───────┴───────┐ │
 │ │ private-1a    │               │ private-1c    │ │
 │ │172.16.10.0/24 │               │172.16.20.0/24 │ │
 │ │ rt → NAT 1a   │               │ rt → NAT 1c   │ │
 │ └───────────────┘               └───────────────┘ │
 └────────────────────────────────────────────────────┘
        VPC Flow Logs ──► S3 (criptografado, versionado, sem acesso público)
```

| Recurso | Quantidade |
|---|---|
| VPC (DNS habilitado) | 1 |
| Subnets públicas / privadas | 2 / 2 (duas AZs) |
| Internet Gateway | 1 |
| NAT Gateway + Elastic IP | 2 (um por AZ, alta disponibilidade) |
| Route tables | 1 pública + 2 privadas |
| VPC Flow Logs → S3 | 1 |
| Bucket S3 (SSE, versionamento, public access block) | 1 |
| Default Security Group sem regras | 1 |

## Boas práticas aplicadas
- Código parametrizado com `variables.tf` e `count` (sem repetição por AZ)
- `default_tags` no provider (Project, Owner, ManagedBy, Env)
- Correções do Checkov vistas em aula: Flow Logs habilitado e Security Group default fechado
- Bucket S3 com criptografia, versionamento e bloqueio de acesso público
- Pipeline GitHub Actions para `apply` e análise com Checkov

## Como executar
```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Para remover tudo (evita custo dos NAT Gateways):
```bash
terraform destroy
```

## Evidências
- Resource Map da VPC: `evidencias/resource-map.png`
- Bucket S3: `evidencias/s3-bucket.png`
