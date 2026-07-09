# Module Dependencies

Environment roots delegate to `modules/stack`, which wires:

```
vpc
 ├── security_groups
 ├── alb
 ├── rds (uses vpc private_db subnets, security_groups.rds)
 └── ecs_service (uses vpc private_app subnets, security_groups.ecs, alb target group)

kms → s3, secrets_manager, rds, cloudwatch (optional log encryption)

secrets_manager → rds (DATABASE_URL secret id), ecs_service (secret injection)

cloudwatch → iam (log group ARNs), ecs_service (log group name)

iam → ecs_service (task roles); uses computed cluster/service ARNs for GitHub OIDC

ecs_service → autoscaling (when min < max)
```

No circular module dependencies. IAM ↔ ECS ordering uses deterministic ARN strings in `stack/locals.tf`.
