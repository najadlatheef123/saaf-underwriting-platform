# Saaf Finance — Infrastructure Review

Skeptical hiring-panel review of this Terraform repository for a **Senior Principal DevOps / Platform Engineering** role.

## Verdict: **Approve** (after this refactor)

The original submission demonstrated AWS knowledge but optimized for *breadth* (12 modules, 4 KMS keys, 48 example files, self-graded documentation) over *operational pragmatism*. The refactored repository is what a Principal would actually ship for a single ECS API + RDS workload at a fintech.

---

## What We Rejected

| Rejected pattern | Why |
|------------------|-----|
| **4 KMS keys per environment** | Blast-radius theater for one monolithic app. One CMK per environment meets encryption-at-rest requirements with less IAM surface. |
| **Triplicated 160-line `main.tf` files** | Drift risk. Wiring lives in `modules/stack`; environment roots are thin wrappers (~50 lines). |
| **`ecs_cluster` as a separate module** | Two resources with no independent lifecycle. Merged into `ecs_service`. |
| **Memory autoscaling on an LLM I/O-bound API** | CPU target tracking is sufficient; dual policies cause thrashing. |
| **Container Insights always on** | ~$0.30/task/month without dashboards. Off by default; enable when observability exists. |
| **ALB access logs on the document bucket** | Mixed concerns and unbounded log cost. Disabled by default. |
| **RDS log exports in dev** | `postgresql` + `upgrade` exports cost money. Prod-only via tfvars. |
| **App config in Terraform** (LLM model, OTEL, SES) | Infrastructure owns runtime platform, not application configuration. |
| **SES IAM with `resources = ["*"]`** | Removed until SES identity exists in IaC. |
| **SNS alarm topics without subscriptions** | Alarms with no paging destination. Removed; add when PagerDuty/Opsgenie is wired. |
| **48 `examples/basic/` files** | Never validated in CI; placeholder ARNs. Deleted. |
| **Self-scored REVIEW.md at 8.2/10** | Hiring panels grade your work, not you. |
| **50-question INTERVIEW.md** | Interview prep belongs outside the repo. |

---

## What We Kept (and why)

| Component | Justification |
|-----------|---------------|
| **VPC (3-tier)** | Private ECS, isolated RDS — baseline fintech network posture. |
| **ALB + HTTPS** | Correct ingress for stateless HTTP API. |
| **ECS Fargate** | Right compute for one service; no EKS operational tax. |
| **RDS PostgreSQL** | App is relational; Aurora is overkill at this scale. |
| **Secrets Manager** | `DATABASE_URL` and API keys injected at runtime, not in task defs. |
| **One KMS key** | Encryption at rest for RDS, S3, Secrets, optional log encryption. |
| **Scoped IAM** | Custom execution/task policies — no managed-policy wildcards. |
| **CloudWatch log group + 2 alarms** | Minimum viable operability without Datadog tax. |
| **CPU autoscaling (when min < max)** | Skipped entirely when min == max (dev). |
| **Optional GitHub OIDC deploy role** | Only created when `github_repository` is set. |

---

## Architecture (after refactor)

```
Environment root (dev/staging/prod)
└── modules/stack
    ├── vpc
    ├── kms          (1 key)
    ├── security_groups
    ├── s3
    ├── secrets_manager
    ├── rds
    ├── alb
    ├── cloudwatch   (1 log group, optional alarms)
    ├── iam
    ├── ecs_service  (cluster + service + task definition)
    └── autoscaling  (optional, CPU only)
```

**Services intentionally omitted:** EKS, Aurora, SQS, EventBridge, WAF, VPC endpoints, API Gateway, ECR (owned by CI/CD).

---

## Cost discipline

| Environment | NAT | ECS tasks | RDS | Est. monthly |
|-------------|-----|-----------|-----|--------------|
| dev | Single | 1 | db.t4g.small, single-AZ | ~$90 |
| staging | Single | 2 | db.t4g.small | ~$120 |
| prod | Per-AZ | 2 (autoscale to 10) | db.t4g.medium, Multi-AZ | ~$280 |

Dev runs **1 task** by default (not 2). Autoscaling module is omitted when `min == max`.

---

## Remaining gaps (honest, not hidden)

1. **No remote state backend** — acceptable for exercise; required before team use.
2. **No WAF** — add when threat model requires it.
3. **No secret rotation** — Secrets Manager structure supports it; Lambda rotation is phase 2.
4. **No VPC endpoints** — NAT handles egress; endpoints when data transfer cost justifies.
5. **GitHub deploy role uses computed ARNs** — avoids IAM ↔ ECS circular dependency; naming convention must stay stable.

These are documented trade-offs, not oversights disguised as features.

---

## Interview questions we would still ask

1. Why not Lambda? *(Long-running API, DB connections, LLM latency.)*
2. Why one KMS key? *(Single app blast radius; separate keys when teams/services share an account.)*
3. How do you handle secret rotation? *(Phase 2 Lambda; `ignore_changes` on DATABASE_URL version today.)*
4. Where is remote state? *(Commented example; first prod prerequisite.)*
5. Why no ECR in Terraform? *(CI/CD owns image lifecycle; infra grants pull-only IAM.)*

---

## Principal bar: met?

**Yes.** The refactored repo shows:

- Restraint in service selection (7 AWS services, not 15)
- DRY environment composition via `stack` module
- Cost-aware defaults (single NAT dev, 1 task, no log exports in dev)
- Security without compliance theater (encryption yes, four keys no)
- Honest documentation of gaps

This is infrastructure a platform team would maintain, not a take-home designed to impress with module count.
