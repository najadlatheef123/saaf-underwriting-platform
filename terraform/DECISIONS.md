# Architecture Decisions

Concise record of infrastructure choices for the Saaf underwriting platform.

## ECS Fargate (not EKS, not Lambda)

Single stateless HTTP API. Fargate eliminates EC2 patching; ECS avoids Kubernetes operational overhead. Lambda is wrong for persistent DB connections and multi-minute LLM calls.

## RDS PostgreSQL (not Aurora)

Application uses standard PostgreSQL. `db.t4g` Graviton instances are cost-effective. Multi-AZ in prod only.

## One KMS key per environment (not four)

RDS, S3, Secrets Manager, and optional CloudWatch log encryption share one CMK. Meets encryption-at-rest requirements without multiplying key policies and IAM statements for a monolithic app.

## Secrets Manager (not SSM Parameter Store)

Native ECS secret injection, rotation-ready, KMS-encrypted. DATABASE_URL written by RDS module on first apply; `ignore_changes` preserves manual rotation.

## Stack module (not triplicated environment roots)

All module wiring lives in `modules/stack`. Environment directories (`dev/`, `staging/`, `prod/`) differ only in `terraform.tfvars` and prod/staging `check` blocks. Prevents drift across 700 lines of duplicated HCL.

## No ECR, no SQS, no EventBridge

- **ECR:** CI/CD publishes images; Terraform grants pull IAM only.
- **SQS / EventBridge:** No async workflow in the current application.

## Autoscaling: CPU only, optional

Target tracking on CPU utilization. Memory policy removed — LLM workloads are I/O-bound. Module skipped when `ecs_min_capacity == ecs_max_capacity` (dev).

## What prod adds via tfvars (not separate code paths)

| Setting | dev | prod |
|---------|-----|------|
| NAT | Single | Per-AZ |
| RDS Multi-AZ | false | true |
| Deletion protection | false | true (RDS + ALB) |
| Log retention | 14 days | 90 days |
| CloudWatch log encryption | false | true |
| S3 versioning | false | true |
| RDS log exports | none | postgresql |
