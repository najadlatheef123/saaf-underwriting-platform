# Terraform Design

## Objective

The infrastructure is designed using a modular Terraform architecture that promotes reusability, maintainability, and separation of concerns. Each module encapsulates a single AWS capability and exposes only the inputs and outputs required by dependent modules.

The objective is to provide a production-ready Infrastructure as Code (IaC) implementation that can be reused across multiple environments while minimizing duplication and simplifying future maintenance.

---

# Design Principles

The Terraform implementation follows the following principles:

- Modular and reusable components
- Single responsibility per module
- Environment isolation
- Consistent naming conventions
- Least-privilege security
- Infrastructure reproducibility
- Clear dependency management
- Minimal coupling between modules

---

# Repository Structure

```
terraform/
│
├── modules/
│   ├── vpc/
│   ├── security_groups/
│   ├── iam/
│   ├── kms/
│   ├── ecr/
│   ├── alb/
│   ├── ecs_cluster/
│   ├── ecs_service/
│   ├── rds/
│   ├── s3/
│   ├── secrets_manager/
│   ├── cloudwatch/
│   └── autoscaling/
│
└── environments/
    ├── dev/
    └── prod/
```

---

# Module Responsibilities

## VPC

Responsible for creating the network foundation.

Resources include:

- VPC
- Internet Gateway
- Public Subnets
- Private Application Subnets
- Private Database Subnets
- Route Tables
- NAT Gateways

Outputs:

- VPC ID
- Public Subnet IDs
- Private Application Subnet IDs
- Private Database Subnet IDs

---

## Security Groups

Defines network access between platform components.

Security groups include:

- Application Load Balancer
- ECS Tasks
- PostgreSQL Database

Network communication follows the principle of least privilege.

---

## IAM

Creates IAM roles and policies required by the platform.

Roles include:

- ECS Task Execution Role
- ECS Task Role
- GitHub Actions Deployment Role (OIDC)

Permissions are scoped to only the AWS resources required by each component.

---

## KMS

Creates customer-managed encryption keys used by platform services requiring enhanced security and auditability.

Encryption keys are used for:

- Amazon RDS
- Amazon S3
- Secrets Manager
- CloudWatch Logs (optional)

---

## ECR

Defines the container registry used for storing application images.

Although the interview does not require deployment, the platform is designed assuming container images are published to Amazon ECR.

---

## Application Load Balancer

Creates the public entry point for the application.

Responsibilities include:

- HTTPS Listener
- Target Group
- Health Checks
- Security Group Association

TLS certificates are managed through AWS Certificate Manager.

---

## ECS Cluster

Creates the compute platform.

Responsibilities:

- ECS Cluster
- Capacity Providers
- CloudWatch Integration

This module is intentionally separated from the application deployment to improve reusability.

---

## ECS Service

Deploys the underwriting agent.

Responsibilities:

- Task Definition
- ECS Service
- Auto Scaling
- Target Group Association
- Secrets Injection

The service is designed to run on AWS Fargate.

---

## Amazon RDS

Creates the PostgreSQL database.

Configuration includes:

- Multi-AZ Deployment
- Automated Backups
- Encryption at Rest
- Performance Monitoring

---

## Amazon S3

Creates the document storage bucket.

Configuration includes:

- Versioning
- Server-Side Encryption
- Lifecycle Policies
- Public Access Block
- Bucket Policies

The bucket stores borrower documentation used during underwriting.

---

## Secrets Manager

Stores sensitive application credentials.

Examples:

- Database Credentials
- Anthropic API Key
- SMTP Credentials (future)
- Third-party API Tokens

Secrets are injected into ECS tasks during runtime.

---

## CloudWatch

Creates operational monitoring resources.

Resources include:

- Log Groups
- Metric Filters
- CloudWatch Alarms

Monitoring focuses on application health, infrastructure utilization, and operational visibility.

---

## Auto Scaling

Responsible for scaling ECS tasks based on workload demand.

Initial scaling policy:

- Minimum Tasks: 2
- Desired Tasks: 2
- Maximum Tasks: 10

Scaling metrics include:

- CPU Utilization
- Memory Utilization

---

# Module Dependency Graph

```
VPC
 │
 ├───────────────┐
 │               │
Security Groups  KMS
 │               │
 │               │
 │         Secrets Manager
 │               │
 │               │
ALB        CloudWatch
 │               │
 │               │
 ECS Cluster
      │
 ECS Service
      │
 ├───────────────┐
 │               │
RDS             S3
```

The dependency graph intentionally avoids circular dependencies and keeps infrastructure loosely coupled.

---

# Environment Strategy

The platform is designed to support multiple deployment environments.

Initial environments include:

- Development
- Production

Each environment references the same reusable Terraform modules while supplying environment-specific variables.

---

# Naming Convention

AWS resources follow a predictable naming strategy.

```
<application>-<environment>-<resource>
```

Examples:

```
saaf-dev-vpc
saaf-prod-alb
saaf-prod-rds
saaf-prod-ecs
```

This improves readability and operational consistency.

---

# Tagging Strategy

Every AWS resource is tagged consistently.

Standard tags include:

- Application
- Environment
- Owner
- ManagedBy
- Repository
- CostCenter
- Terraform

This enables cost allocation, governance, inventory management, and operational visibility.

---

# Design Rationale

The infrastructure favors operational simplicity over unnecessary complexity.

Amazon ECS on AWS Fargate was selected instead of Kubernetes because the workload consists of a single stateless containerized service that does not require Kubernetes-specific capabilities.

Infrastructure is intentionally modular to support future platform growth while maintaining clear ownership boundaries and minimizing code duplication.

The overall architecture aligns with the AWS Well-Architected Framework, emphasizing:

- Operational Excellence
- Security
- Reliability
- Performance Efficiency
- Cost Optimization
