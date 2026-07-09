# Runbook: Deployment Rollback

## Purpose

This runbook describes the procedure for safely rolling back a failed deployment of the Saaf Underwriting Agent running on Amazon ECS Fargate.

The objective is to restore the last known healthy version of the application while minimizing customer impact and preserving system integrity.

---

# Impact

A failed deployment may result in:

- Increased HTTP 5XX errors
- Unhealthy ECS tasks
- Failed ALB health checks
- Elevated application latency
- Service unavailability
- Failed underwriting requests

Business impact includes interruption of loan processing and borrower communications.

---

# Detection

Potential indicators include:

## CloudWatch Alarms

- HTTPCode_Target_5XX_Count
- HealthyHostCount
- ECS RunningTaskCount
- TargetResponseTime

---

## ECS Events

Examples:

- Deployment failed
- Deployment circuit breaker triggered
- Tasks continuously restarting
- Container health check failures

---

## Application

Health endpoints return errors.

```
GET /healthz
```

or

```
GET /readyz
```

returns anything other than HTTP 200.

---

# Rollback Criteria

Rollback should be initiated when:

- Production health checks fail
- New tasks fail to stabilize
- Error rate increases significantly
- Critical functionality is unavailable
- Deployment circuit breaker activates

Rollback should not be delayed while investigating the root cause.

Restore service first.

---

# Investigation

Before rolling back determine:

- What changed?
- Was infrastructure modified?
- Was only the application image updated?
- Were secrets changed?
- Was a new task definition deployed?

Collect:

- Deployment timestamp
- Task definition revision
- Container image tag
- CloudWatch logs

---

# Rollback Procedure

## Step 1

Identify the previous stable ECS task definition.

Example:

```
Revision 17  ← Stable
Revision 18  ← Failed
```

---

## Step 2

Update the ECS Service to use the previous task definition revision.

Example:

```
Revision 17
```

---

## Step 3

Force a new deployment.

This launches replacement tasks using the previously validated application version.

---

## Step 4

Monitor deployment progress.

Confirm:

- Desired Tasks reached
- Running Tasks reached
- No task failures
- Healthy targets registered

---

## Step 5

Observe CloudWatch metrics.

Verify:

- Error rate decreasing
- Healthy host count increasing
- CPU normal
- Memory normal

---

# Infrastructure Rollback

If the deployment included Terraform changes:

1. Review Terraform plan.
2. Identify infrastructure modifications.
3. Revert the Git commit.
4. Execute:

```bash
terraform plan
terraform apply
```

Confirm infrastructure matches the previous stable configuration.

---

# Verification

Verify:

## ECS

- Running Tasks = Desired Tasks
- Stable service
- No restart loops

---

## ALB

- Healthy Targets
- Successful health checks
- No target failures

---

## Application

Verify:

```
GET /healthz
```

returns

```
200 OK
```

---

Verify:

```
GET /readyz
```

returns

```
200 OK
```

---

Execute a representative underwriting request.

Expected outcome:

- Successful response
- Audit record written
- No application exceptions

---

# Communication

Notify stakeholders:

- Rollback initiated
- Expected recovery time
- Service restored
- Root cause investigation in progress

If customer impact occurred, follow the organization's incident communication process.

---

# Root Cause Analysis

Rollback restores service but does not resolve the underlying issue.

Following recovery:

- Review deployment logs
- Review CloudWatch metrics
- Review application logs
- Compare configuration changes
- Compare Terraform changes
- Compare container image changes

Document all findings.

---

# Prevention

Recommended improvements:

- Blue/Green deployments
- Automated canary releases
- Deployment circuit breaker
- Automated rollback
- Progressive traffic shifting
- Additional pre-deployment validation
- Expanded integration testing

---

# Success Criteria

The rollback is considered successful when:

- ECS service is stable
- All tasks are healthy
- ALB reports healthy targets
- CloudWatch alarms return to OK
- Customer traffic is successfully processed
- Error rates return to baseline

---

# References

- terraform/modules/ecs_service
- terraform/modules/alb
- .github/workflows/ci.yml
- docs/operations.md
- docs/request-flow.md
