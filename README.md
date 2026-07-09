# Saaf Underwriting Agent Infrastructure

> **Senior DevOps Engineer – Infrastructure Design & Platform Engineering Take-Home Submission**

---

# Executive Summary

This repository contains the infrastructure design, Infrastructure-as-Code (IaC) implementation, operational documentation, and deployment strategy for the **Saaf Finance Underwriting Assist Agent**.

The objective of this submission is not to extend or modify the application itself, but to design and implement a production-ready AWS platform capable of operating the service securely, reliably, and at scale.

The solution has been designed using AWS managed services wherever appropriate, emphasizing operational simplicity, security, maintainability, and infrastructure automation. Every architectural decision has been documented together with its associated trade-offs to demonstrate engineering reasoning rather than simply provisioning cloud resources.

The platform has been designed following the principles of the AWS Well-Architected Framework with particular focus on:

- Operational Excellence
- Security
- Reliability
- Performance Efficiency
- Cost Optimization

The resulting repository is intended to resemble an internal Platform Engineering project rather than an interview exercise.

---

# Assignment Scope

This repository focuses exclusively on the infrastructure required to operate the provided underwriting-assist application in a production AWS environment.

The implementation includes:

- Production-oriented AWS architecture
- Modular Terraform implementation
- Environment separation
- Infrastructure documentation
- Security architecture
- Operational runbooks
- CI/CD workflows
- Architecture diagrams
- Design decision records
- AI-assisted development documentation

The application source code supplied by Saaf Finance has intentionally been treated as an immutable workload.

No modifications have been made to the business logic of the application.

---

# Solution Overview

The underwriting-assist agent is deployed as a containerized FastAPI application running on **Amazon ECS Fargate** behind an **Application Load Balancer**.

Supporting AWS services provide persistence, secret management, document storage, monitoring, logging, encryption, and operational visibility.

High-level architecture:

```
                    Internet
                        │
                Application Load Balancer
                        │
                Amazon ECS (Fargate)
                        │
        ┌───────────────┼────────────────┐
        │               │                │
        ▼               ▼                ▼
 Amazon RDS      Amazon S3      Secrets Manager
 PostgreSQL      Loan Files         Runtime Secrets
        │
        ▼
 Amazon CloudWatch
```

The platform is deployed within a dedicated Amazon VPC spanning two Availability Zones, with all compute and database resources isolated inside private subnets.

---

# Design Goals

The platform was designed with the following engineering objectives.

## Security

- Private-by-default networking
- Least-privilege IAM
- Encryption at rest
- Encryption in transit
- Centralized secret management
- Comprehensive audit logging

---

## Reliability

- Multi-AZ deployment
- Health-based load balancing
- Stateless application containers
- Automated task recovery
- Managed AWS services
- Infrastructure reproducibility

---

## Maintainability

- Modular Terraform architecture
- Consistent naming conventions
- Shared tagging strategy
- Environment separation
- Clear documentation
- Operational runbooks

---

## Scalability

- Horizontal application scaling
- ECS Service Auto Scaling
- Stateless compute layer
- Managed PostgreSQL
- Object storage using Amazon S3

---

## Operational Excellence

- Infrastructure as Code
- Automated validation
- Standardized deployments
- Centralized monitoring
- Documented operational procedures

---

# Architecture Overview

The solution follows a layered architecture.

```
Client
   │
HTTPS
   │
Application Load Balancer
   │
Amazon ECS Fargate
   │
────────────────────────────────────────────
Application Services

• PostgreSQL
• Amazon S3
• Secrets Manager
• Amazon SES
• Anthropic API
────────────────────────────────────────────

Platform Services

• CloudWatch
• IAM
• KMS
• VPC
• Security Groups
```

Additional diagrams are available under:

```
diagrams/
```

Detailed request flow is documented in:

```
docs/request-flow.md
```

---

# Repository Structure

```
.
├── ai-notes/
├── diagrams/
├── docs/
├── examples/
├── runbooks/
├── src/
├── terraform/
├── tests/
├── .github/
├── Dockerfile
├── pyproject.toml
└── README.md
```

Repository organization intentionally separates application code from infrastructure and operational artifacts.

| Directory | Purpose |
|-----------|---------|
| docs | Architecture, design decisions, security and operational documentation |
| diagrams | Infrastructure diagrams |
| terraform | Infrastructure as Code |
| runbooks | Incident response documentation |
| ai-notes | AI-assisted development notes |
| src | Reference application provided by Saaf |
| tests | Application smoke tests |
| .github | CI/CD workflows |

---

# Documentation Index

The repository contains the following documentation.

| Document | Purpose |
|-----------|---------|
| architecture-decisions.md | Records architectural decisions and rationale |
| request-flow.md | End-to-end request lifecycle |
| infrastructure-design.md | Terraform architecture and module design |
| security.md | Security architecture and controls |
| operations.md | Operational procedures |
| workload.md | Application workload analysis |

Terraform-specific documentation is located within:

```
terraform/
```

Operational documentation is located within:

```
runbooks/
```

---

# Guiding Engineering Principles

Throughout this implementation the following engineering principles were consistently applied.

## Simplicity

Infrastructure should remain as simple as possible while satisfying functional and non-functional requirements.

Complexity should only be introduced when justified by measurable business value.

---

## Managed Services First

AWS managed services were preferred over self-managed infrastructure wherever appropriate.

Examples include:

- Amazon ECS Fargate
- Amazon RDS
- Amazon S3
- AWS Secrets Manager
- Amazon CloudWatch

This reduces operational overhead while improving reliability and security.

---

## Infrastructure as Code

All infrastructure is defined using Terraform.

Infrastructure changes should be:

- Version controlled
- Peer reviewed
- Repeatable
- Auditable

Manual infrastructure changes are discouraged.

---

## Security by Design

Security controls have been incorporated into the infrastructure rather than relying solely on application developers.

Examples include:

- IAM least privilege
- Private networking
- KMS encryption
- Secrets Manager
- Security Groups
- CloudWatch auditing

---

## Operational Visibility

Every production platform should provide sufficient telemetry to support effective operations.

The solution therefore emphasizes:

- Centralized logging
- Infrastructure metrics
- Health monitoring
- Alerting
- Operational documentation

Operational excellence is treated as a first-class design objective rather than an afterthought.


---

# Infrastructure Components

The platform has been designed around managed AWS services that provide a balance between operational simplicity, reliability, security, and scalability.

Each service has been selected based on the application's current workload while preserving a clear path for future growth.

| AWS Service | Purpose |
|-------------|---------|
| Amazon VPC | Network isolation |
| Application Load Balancer | HTTPS ingress and traffic distribution |
| Amazon ECS Fargate | Container orchestration |
| Amazon RDS PostgreSQL | Relational database |
| Amazon S3 | Borrower document storage |
| AWS Secrets Manager | Runtime secret management |
| AWS KMS | Encryption at rest |
| Amazon CloudWatch | Logging, monitoring, metrics and alarms |
| Amazon SES | Outbound borrower communication |
| IAM | Authentication and authorization |

---

# Networking

The infrastructure is deployed inside a dedicated Amazon VPC spanning two Availability Zones.

## Network Layout

```
VPC
│
├── AZ-1
│   ├── Public Subnet
│   │      ├── Application Load Balancer
│   │      └── NAT Gateway
│   │
│   ├── Private Application Subnet
│   │      └── ECS Tasks
│   │
│   └── Private Database Subnet
│          └── Amazon RDS
│
└── AZ-2
    ├── Public Subnet
    │      ├── Application Load Balancer
    │      └── NAT Gateway
    │
    ├── Private Application Subnet
    │      └── ECS Tasks
    │
    └── Private Database Subnet
           └── Amazon RDS
```

The architecture separates public-facing resources from application and database tiers to minimize attack surface and support defense-in-depth.

---

# Availability Zones

The solution uses **two Availability Zones**.

This decision was made after evaluating the application's availability requirements against infrastructure complexity and operational cost.

Two Availability Zones provide:

- High availability
- Fault tolerance
- Automatic failover
- Load balancing
- Simplified networking
- Lower operational cost than a three-AZ deployment

The current workload does not justify the additional complexity of a three Availability Zone architecture.

---

# Container Platform

The application is deployed using **Amazon ECS on AWS Fargate**.

Reasons for selecting ECS Fargate include:

- Fully managed container orchestration
- No EC2 instance management
- Native AWS integration
- Simple operational model
- Automatic scaling
- Reduced maintenance burden

The application consists of a single stateless service and does not currently require Kubernetes-specific capabilities.

---

# Load Balancing

An internet-facing Application Load Balancer provides the public entry point for the platform.

Responsibilities include:

- TLS termination
- Health checking
- Traffic distribution
- High availability
- Future path-based routing

Health checks target the application's readiness endpoint.

```
GET /readyz
```

Only healthy ECS tasks receive production traffic.

---

# Data Layer

Persistent application data is stored in **Amazon RDS PostgreSQL**.

Configuration includes:

- Multi-AZ deployment
- Automated backups
- Point-in-Time Recovery
- Encryption using AWS KMS
- Automated maintenance
- Storage autoscaling

Amazon RDS was selected over Aurora because the workload does not currently require Aurora's advanced scalability characteristics while benefiting from PostgreSQL compatibility and reduced operational complexity.

---

# Object Storage

Borrower documentation is stored within Amazon S3.

Bucket configuration includes:

- Versioning
- Server-side encryption
- Public access block
- Lifecycle policies
- Least-privilege bucket policies

Amazon S3 provides durable, highly available object storage while keeping large documents outside the relational database.

---

# Secret Management

Sensitive configuration values are stored in AWS Secrets Manager.

Examples include:

- Database credentials
- Anthropic API key
- Future third-party credentials

Secrets are injected into ECS tasks during runtime.

No secrets are stored within:

- Source code
- Terraform variables
- Container images
- Git repository

---

# Identity and Access Management

IAM permissions follow the principle of least privilege.

Separate roles are defined for:

- ECS Task Execution
- ECS Task Runtime
- Future GitHub OIDC Deployments

Permissions are scoped only to the AWS resources required by each workload.

Long-lived AWS credentials are intentionally avoided.

---

# Encryption Strategy

## Encryption at Rest

The following resources are encrypted using AWS Key Management Service (KMS):

- Amazon RDS
- Amazon S3
- AWS Secrets Manager
- CloudWatch Log Groups

Customer-managed KMS keys are recommended for resources storing financial information or Personally Identifiable Information (PII).

---

## Encryption in Transit

TLS encryption is enforced for all network communication.

Examples include:

- Client → Application Load Balancer
- ALB → ECS
- ECS → PostgreSQL
- ECS → Amazon S3
- ECS → AWS Secrets Manager
- ECS → Amazon SES
- ECS → Anthropic API

---

# Security Architecture

Security has been incorporated into the infrastructure from the outset rather than treated as an afterthought.

Primary security controls include:

- Private application subnets
- Private database subnets
- Least-privilege IAM
- Security Groups
- KMS encryption
- Secrets Manager
- CloudWatch logging
- Public access restrictions
- Security by default

Detailed information is available in:

```
docs/security.md
```

---

# Observability

Operational visibility is provided using Amazon CloudWatch.

The platform captures:

## Logs

- Application logs
- ECS logs
- Infrastructure events

## Metrics

- ECS CPU
- ECS Memory
- ALB Request Count
- ALB Target Health
- RDS Utilization
- Storage Capacity

## Alarms

CloudWatch alarms are configured for critical operational events including:

- High CPU utilization
- High memory utilization
- ECS task failures
- Database availability
- Target group health
- Storage thresholds

The objective is to detect failures before they become customer-facing incidents.

---

# Auto Scaling

Application capacity is scaled horizontally using ECS Service Auto Scaling.

Initial configuration:

| Setting | Value |
|---------|------|
| Minimum Tasks | 2 |
| Desired Tasks | 2 |
| Maximum Tasks | 10 |

Scaling policies are based on:

- CPU utilization
- Memory utilization

Future enhancements may include scaling based on ALB Request Count or custom application metrics.

---

# CI/CD Strategy

Infrastructure changes are intended to follow a GitOps workflow.

```
Developer
    │
    ▼
GitHub Repository
    │
    ▼
GitHub Actions
    │
    ├── Terraform Format
    ├── Terraform Validate
    ├── TFLint
    ├── Checkov
    ├── Ruff
    ├── Pytest
    ├── Docker Build
    └── Security Scanning
```

The CI/CD pipeline emphasizes validation and quality gates before infrastructure changes are promoted between environments.

Deployment automation has intentionally been kept independent from infrastructure provisioning to maintain separation of concerns.

---

# Terraform Architecture

Infrastructure is implemented using a modular Terraform architecture.

Each module has a single responsibility and exposes only the inputs and outputs required by dependent modules.

Current modules include:

- VPC
- Security Groups
- IAM
- KMS
- S3
- Secrets Manager
- RDS
- Application Load Balancer
- ECS Cluster
- ECS Service
- CloudWatch
- Auto Scaling

Environment-specific configurations are maintained separately for:

- Development
- Staging
- Production

This enables consistent infrastructure while allowing environment-specific configuration through variables.

---

# Architecture Decisions and Trade-offs

Throughout this implementation, architectural decisions were made with the objective of balancing operational simplicity, security, reliability, and future scalability.

Rather than maximizing the number of AWS services used, the design intentionally favors the simplest architecture capable of satisfying the application's current requirements while preserving a clear path for future evolution.

---

## ECS Fargate instead of Amazon EKS

The application consists of a single stateless containerized service.

Amazon ECS on AWS Fargate provides:

- Fully managed container orchestration
- Native AWS integration
- Lower operational overhead
- No worker node management
- Simplified security model

Although Kubernetes provides greater flexibility for large-scale microservice platforms, its operational complexity is not justified for the current workload.

---

## Amazon RDS PostgreSQL instead of Amazon Aurora

Amazon RDS PostgreSQL was selected because:

- Existing application already targets PostgreSQL
- Lower operational complexity
- Lower cost
- Mature backup and recovery capabilities
- Multi-AZ support

Aurora becomes attractive when extremely high throughput, rapid scaling, or global database capabilities become business requirements.

---

## Amazon CloudWatch instead of Prometheus

CloudWatch provides native integration with:

- ECS
- Application Load Balancer
- RDS
- CloudWatch Logs
- CloudWatch Alarms

For a single AWS-hosted workload, CloudWatch significantly reduces operational complexity.

Prometheus would become a stronger choice for:

- Large Kubernetes environments
- Multi-cloud deployments
- Extensive custom metrics
- Existing Prometheus ecosystem

---

## AWS Secrets Manager instead of Systems Manager Parameter Store

Sensitive application credentials are stored within AWS Secrets Manager.

Reasons include:

- Native secret rotation
- Secret versioning
- Fine-grained IAM integration
- Cross-region replication support
- Designed specifically for credential management

AWS Systems Manager Parameter Store remains an excellent solution for application configuration, but Secrets Manager is more appropriate for sensitive credentials.

---

## Two Availability Zones instead of Three

The platform spans two Availability Zones.

This provides:

- High availability
- Fault tolerance
- Load balancing
- Database failover

The application's availability requirements do not currently justify the additional networking complexity and infrastructure cost associated with a third Availability Zone.

---

## Why No Kubernetes

Kubernetes was intentionally not selected.

Current workload characteristics:

- Single application
- Stateless containers
- Moderate traffic
- Simple deployment model

ECS Fargate satisfies these requirements with significantly lower operational overhead.

---

## Why No Amazon SQS

The application currently exposes a synchronous request/response API.

There is no business requirement for:

- Background workers
- Queue buffering
- Eventual consistency
- Long-running asynchronous processing

Introducing SQS would increase architectural complexity without solving a current problem.

Future versions could introduce asynchronous processing if:

- LLM latency increases significantly
- Background document processing is introduced
- Email delivery becomes asynchronous

---

## Why No EventBridge

The current application follows a straightforward synchronous request lifecycle.

There is no requirement for:

- Event fan-out
- Event routing
- Event-driven workflows

Should the platform evolve into a broader event-driven architecture, Amazon EventBridge would become an appropriate integration mechanism.

---

# Security Summary

The platform follows a defense-in-depth strategy.

Primary controls include:

- Private application subnets
- Private database subnets
- Security Groups
- IAM least privilege
- AWS KMS encryption
- Secrets Manager
- CloudWatch auditing
- S3 public access block
- TLS encryption

Security controls are implemented within the infrastructure rather than relying solely on application developers.

---

# Reliability Strategy

The platform has been designed to minimize both planned and unplanned downtime.

Reliability features include:

- Multi-AZ deployment
- Application Load Balancer
- ECS task replacement
- RDS Multi-AZ
- Automated backups
- CloudWatch monitoring
- Health checks
- Auto Scaling

Infrastructure components have been selected to minimize operational burden while maximizing service availability.

---

# Failure Scenarios

The operational design considers several common production failure scenarios.

## ECS Task Failure

Detection:

- ALB health checks
- ECS service events
- CloudWatch alarms

Recovery:

- ECS automatically replaces unhealthy tasks.
- Load balancer routes traffic only to healthy targets.

---

## Database Failure

Detection:

- CloudWatch alarms
- RDS metrics
- ECS readiness failures

Recovery:

- Automatic Multi-AZ failover
- ECS reconnects using managed database endpoint

---

## High CPU Utilization

Detection:

- CloudWatch CPU alarms

Recovery:

- ECS Service Auto Scaling launches additional tasks.
- ALB distributes traffic automatically.

---

## Secret Rotation

Secrets are externalized within AWS Secrets Manager.

Future secret rotation can occur without rebuilding container images.

---

## Application Failure

Application health is continuously monitored using:

```
GET /healthz
GET /readyz
```

Unhealthy tasks are automatically removed from service.

---

# Operational Runbooks

Operational procedures are documented separately within the repository.

Current runbooks include:

- Database Connectivity Failure
- ECS Service Failure
- Deployment Rollback

Each runbook documents:

- Symptoms
- Detection
- Diagnosis
- Recovery
- Validation
- Post-Incident Review

---

# AI-Assisted Development

AI-assisted tooling was used throughout the implementation to improve productivity while maintaining engineering ownership.

The following tools were used:

| Tool | Purpose |
|------|---------|
| Claude | Terraform implementation and repository scaffolding |
| ChatGPT | Architecture design, documentation, engineering review, trade-off analysis and interview preparation |
| Cursor | Code navigation, editing and refactoring |

All AI-generated content was reviewed, validated, and adapted before inclusion within the repository.

Final architectural decisions, trade-offs, and implementation choices remain the responsibility of the repository author.

Additional information is available under:

```
ai-notes/
```

---

# Assumptions

The following assumptions were made during the design process.

- Single AWS Region deployment
- Moderate production workload
- Stateless application containers
- PostgreSQL remains the system of record
- Anthropic API remains externally available
- No multi-region disaster recovery requirement
- No Kubernetes requirement
- No asynchronous processing requirement

These assumptions directly influenced several architectural decisions documented throughout this repository.

---

# Future Improvements

Potential future enhancements include:

- Blue/Green deployments
- Multi-region disaster recovery
- AWS WAF
- Amazon EventBridge
- Amazon SQS
- Amazon ElastiCache
- AWS Security Hub
- AWS GuardDuty
- OpenTelemetry
- AWS X-Ray
- FinOps dashboards
- GitHub OIDC deployments
- Automated secret rotation
- Continuous compliance validation

The current architecture intentionally remains conservative, introducing additional complexity only when supported by business requirements.

---

# Validation

Infrastructure quality is intended to be validated using:

```bash
terraform fmt -recursive
terraform validate
tflint
checkov
pytest
ruff
docker build .
```

Static analysis, security validation, formatting, and application smoke tests are incorporated into the CI/CD pipeline.

---

# Conclusion

This repository represents a production-oriented infrastructure implementation for the Saaf Underwriting Assist Agent.

The design emphasizes simplicity, security, operational excellence, and maintainability while remaining aligned with the AWS Well-Architected Framework.

Rather than maximizing architectural complexity, the solution focuses on delivering a robust platform that is straightforward to understand, operate, and extend.

The repository has been structured to resemble an internal Platform Engineering project, with modular Infrastructure-as-Code, comprehensive documentation, operational runbooks, and clearly documented engineering decisions.
