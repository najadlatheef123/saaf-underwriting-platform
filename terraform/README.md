# Terraform — Saaf Underwriting Platform

Production-oriented IaC for a single **ECS Fargate API + RDS PostgreSQL** workload.

Design principle: **minimum AWS services required**, not maximum modules impressing a checklist.

## Layout

```
terraform/
├── modules/
│   ├── stack/           # Composes all modules — single wiring point
│   ├── vpc/
│   ├── security_groups/
│   ├── kms/             # One CMK per environment
│   ├── s3/
│   ├── secrets_manager/
│   ├── rds/
│   ├── alb/
│   ├── ecs_service/     # Cluster + service + task definition
│   ├── cloudwatch/
│   ├── iam/
│   └── autoscaling/     # Optional (CPU only)
├── environments/
│   ├── dev/             # Thin wrapper → modules/stack
│   ├── staging/
│   └── prod/
└── docs/
    └── module-dependencies.md
```

## What this provisions

| Service | Purpose |
|---------|---------|
| VPC + NAT | Private ECS, isolated RDS |
| ALB | HTTPS ingress, `/readyz` health checks |
| ECS Fargate | Application runtime |
| RDS PostgreSQL 16 | Application database |
| S3 | Document storage (SSE-KMS) |
| Secrets Manager | DATABASE_URL, ANTHROPIC_API_KEY |
| KMS | One key — RDS, S3, Secrets, optional logs |
| CloudWatch | Log group + ECS/ALB alarms |
| IAM | Scoped task execution/task roles; optional GitHub OIDC |

**Not provisioned:** ECR (CI/CD), EKS, Aurora, SQS, EventBridge, WAF, VPC endpoints.

## Usage

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edit required values: owner, repository, acm_certificate_arn

terraform init
terraform validate
terraform plan
```

Environment differences are **tfvars only** — same `main.tf` wiring via `modules/stack`.

## Documentation

| File | Purpose |
|------|---------|
| [REVIEW.md](REVIEW.md) | Hiring-panel review — what was rejected and why |
| [DECISIONS.md](DECISIONS.md) | Architecture decisions (concise) |
| [VALIDATION.md](VALIDATION.md) | fmt, validate, plan instructions |

## Requirements

- Terraform >= 1.5.0
- AWS provider ~> 5.0
