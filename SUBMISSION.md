# Saaf Finance – Senior DevOps Engineer Take-Home Submission

**Candidate:** Najad Latheef

---

# Introduction

Thank you for reviewing my submission.

The objective of this exercise was to design and implement the infrastructure required to operate the Saaf Underwriting Assist Agent in a production AWS environment.

Rather than focusing on deploying the greatest number of AWS services, I chose to build a platform that emphasizes simplicity, operational excellence, security, reliability, and maintainability.

Wherever architectural alternatives existed, I intentionally documented the associated trade-offs and selected the option that best fit the workload described in the assignment.

---

# What Was Delivered

This repository contains:

- Modular Terraform infrastructure
- Multi-environment support (Development, Staging, Production)
- Production-oriented AWS architecture
- GitHub Actions CI workflows
- Architecture documentation
- Security documentation
- Architecture trade-off analysis
- Operational runbooks
- AI usage documentation
- Architecture diagrams

---

# Repository Guide

The repository is organized into the following sections.

| Directory | Description |
|------------|-------------|
| terraform/ | Infrastructure as Code |
| docs/ | Architecture and design documentation |
| runbooks/ | Operational procedures |
| diagrams/ | Architecture diagrams |
| ai-notes/ | AI-assisted development notes |
| .github/workflows/ | CI workflows |
| src/ | Reference application provided by Saaf |

---

# Architecture Summary

The platform is designed around managed AWS services.

```
Internet
    │
Application Load Balancer
    │
Amazon ECS (Fargate)
    │
──────────────────────────────
│            │             │
Amazon RDS   Amazon S3   Secrets Manager
    │
CloudWatch
```

Supporting platform services include:

- Amazon VPC
- Security Groups
- IAM
- AWS KMS
- Amazon CloudWatch
- Amazon SES

---

# Design Philosophy

The primary design principles were:

- Prefer managed AWS services.
- Keep infrastructure simple.
- Design for operational excellence.
- Apply security by default.
- Automate infrastructure.
- Document architectural decisions.
- Optimize for maintainability.

The repository intentionally avoids unnecessary complexity where the workload does not justify it.

---

# Key Architectural Decisions

Some notable design decisions include:

- ECS Fargate instead of Kubernetes
- Amazon RDS PostgreSQL instead of Aurora
- Amazon CloudWatch instead of Prometheus
- AWS Secrets Manager instead of Parameter Store
- Two Availability Zones instead of three
- Stateless application containers
- Infrastructure as Code using Terraform

Detailed reasoning is available in:

```
docs/tradeoffs.md
```

---

# Security Highlights

The platform incorporates multiple security controls including:

- Private application subnets
- Private database subnets
- IAM least privilege
- KMS encryption
- Secrets Manager
- Security Groups
- TLS encryption
- CloudWatch logging

Additional details are documented in:

```
docs/security.md
```

---

# Operational Readiness

Operational documentation includes:

- Database failure recovery
- ECS service recovery
- Deployment rollback
- Auto Scaling investigation

These runbooks are located under:

```
runbooks/
```

---

# AI Usage

AI-assisted development tools were used throughout the implementation to improve productivity and accelerate documentation and Infrastructure-as-Code generation.

All generated content was reviewed, validated, and adapted before inclusion.

Final engineering decisions remained under my control.

Details are available in:

```
ai-notes/
```

---

# Assumptions

The implementation assumes:

- Single AWS Region
- Moderate production workload
- Stateless application containers
- PostgreSQL as the primary datastore
- Managed AWS services preferred
- Infrastructure managed exclusively through Terraform

These assumptions are documented in:

```
docs/assumptions.md
```

---

# Future Enhancements

Several capabilities were intentionally deferred because they are not currently justified by the workload.

Examples include:

- Blue/Green deployments
- AWS WAF
- Event-driven architecture
- Amazon SQS
- Amazon EventBridge
- OpenTelemetry
- Multi-region disaster recovery
- Amazon EKS

These enhancements are documented in:

```
docs/future-improvements.md
```

---

# Suggested Review Order

For reviewers, I recommend the following order:

1. README.md
2. diagrams/
3. docs/architecture-decisions.md
4. docs/tradeoffs.md
5. terraform/
6. .github/workflows/
7. runbooks/
8. ai-notes/

This sequence provides the architectural context before reviewing the implementation.

---

# Closing Remarks

This exercise was approached as a production infrastructure design rather than a coding exercise.

My goal was to produce a solution that reflects the practices I would apply when designing, operating, and maintaining a production platform as a Senior DevOps / Platform Engineer.

Thank you for taking the time to review my submission. I look forward to discussing the design decisions, trade-offs, and operational considerations during the technical review.
