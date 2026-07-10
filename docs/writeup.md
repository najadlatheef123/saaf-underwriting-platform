# Solution Write-up

## Overview

The objective of this exercise was to design the infrastructure required to operate the Saaf Underwriting Assist Agent in a production AWS environment. Rather than extending the application itself, I focused on designing a secure, reliable, observable, and maintainable platform using managed AWS services and Infrastructure as Code.

The solution follows the principle of choosing the simplest architecture that satisfies the workload while remaining easy to operate and evolve.

---

## Architecture

The application is deployed as a containerized FastAPI service on Amazon ECS using AWS Fargate behind an Application Load Balancer.

The platform is deployed within a dedicated VPC spanning two Availability Zones. Public subnets host the load balancer, while ECS tasks and the PostgreSQL database operate entirely within private subnets.

Supporting services include:

- Amazon RDS PostgreSQL
- Amazon S3
- AWS Secrets Manager
- AWS KMS
- Amazon CloudWatch
- Amazon SES

---

## Infrastructure

Infrastructure is implemented using modular Terraform.

The repository is organized into reusable modules covering networking, security, compute, storage, monitoring, and scaling. Separate Terraform roots are maintained for development, staging, and production environments to encourage consistent deployments across environments.

---

## Security

Security was incorporated throughout the design rather than added afterwards.

Key controls include:

- Private application and database subnets
- Least-privilege IAM policies
- AWS Secrets Manager for credentials
- AWS KMS encryption
- TLS for data in transit
- Security Groups restricting network access
- CloudWatch logging and monitoring

---

## Operations

Operational readiness was considered a first-class requirement.

The repository includes:

- GitHub Actions validation workflows
- Operational runbooks
- Architecture Decision Records
- Monitoring and alerting strategy
- Failure scenario analysis
- Documentation of design assumptions and trade-offs

---

## Design Decisions

Several architectural alternatives were evaluated during the design process.

Examples include:

- ECS Fargate instead of Amazon EKS
- Amazon RDS instead of Aurora
- Amazon CloudWatch instead of Prometheus
- AWS Secrets Manager instead of Parameter Store
- Two Availability Zones instead of three

These decisions were made to reduce operational complexity while satisfying the application's current requirements.

---

## AI-Assisted Development

AI-assisted tooling was used to accelerate implementation, documentation, and Infrastructure-as-Code development.

All generated content was reviewed, validated, and adapted before inclusion. Final architectural decisions, implementation choices, and trade-offs remain my own.

---

## Conclusion

The resulting solution emphasizes operational simplicity, security, reliability, and maintainability. Rather than maximizing the number of AWS services used, the design focuses on building a production-ready platform that can be operated effectively today while providing a clear path for future growth.
