# Runbook: ECS Service Failure

## Purpose

This runbook describes the investigation and recovery process for failures affecting the Amazon ECS Fargate service hosting the Saaf Underwriting Agent.

The objective is to restore application availability while minimizing customer impact and identifying the underlying root cause.

---

# Impact

Typical customer impact includes:

- Application unavailable
- HTTP 503 responses
- Increased latency
- Failed underwriting requests
- ALB target failures
- Intermittent service availability

Business impact:

- Underwriting workflow interrupted
- Delayed borrower communication
- Increased operational support requests

---

# Detection

Potential indicators include:

## CloudWatch Alarms

- ECS Service RunningTaskCount
- ECS CPU Utilization
- ECS Memory Utilization
- ALB HealthyHostCount
- ALB TargetResponseTime
- HTTPCode_Target_5XX_Count

---

## ECS Events

Examples:

- Task failed to start
- Task stopped unexpectedly
- Unable to place task
- Failed container health check

---

## Application

```
GET /healthz
```

Returns:

```
503
```

or

Connection timeout.

---

# Initial Assessment

Determine:

- Is the issue affecting all tasks?
- Did it begin after a deployment?
- Are tasks continuously restarting?
- Is the ALB reporting unhealthy targets?
- Are AWS services healthy?

---

# Investigation

## Step 1

Check ECS Service.

Verify:

- Desired Count
- Running Count
- Pending Count

Expected:

Running = Desired

---

## Step 2

Review ECS Events.

Look for:

- Resource shortages
- Health check failures
- IAM permission failures
- Task placement failures
- Image pull failures

---

## Step 3

Inspect Task Status.

Check:

- Exit Code
- Stop Reason
- Container Status

Determine whether failures are application-related or infrastructure-related.

---

## Step 4

Review CloudWatch Logs.

Search for:

- Python exceptions
- Database errors
- Secrets Manager failures
- Startup failures
- Out-of-memory errors

---

## Step 5

Verify Load Balancer Health.

Check:

- Target Group
- Healthy Targets
- Failed Health Checks
- Health Check Path

Expected:

```
/readyz
```

returns HTTP 200.

---

## Step 6

Verify Task Definition.

Confirm:

- Correct container image
- CPU
- Memory
- Environment variables
- Secrets
- IAM Roles

---

## Step 7

Verify Image Availability.

Confirm:

- Image exists
- Tag is correct
- Repository permissions
- Successful image pull

---

# Recovery Procedures

## Scenario 1

Application Crash

Action:

Restart service.

```
Force New Deployment
```

Monitor new task startup.

---

## Scenario 2

Failed Deployment

Rollback to the previous task definition revision.

Verify application health before restoring production traffic.

---

## Scenario 3

Resource Exhaustion

Increase:

- CPU
- Memory

or

Scale ECS tasks horizontally.

---

## Scenario 4

Container Image Failure

Deploy last known good image.

Confirm:

- Image digest
- Tag
- Startup logs

---

## Scenario 5

Health Check Failure

Validate:

```
GET /readyz
```

returns

```
200 OK
```

Adjust health check grace period if startup requires additional time.

---

# Verification

Confirm:

## ECS

- Desired Tasks = Running Tasks
- No restarting tasks
- Stable service

---

## ALB

- Healthy targets
- No HTTP 5XX
- Response time normal

---

## CloudWatch

- No active alarms
- CPU normal
- Memory normal

---

## Application

Execute a sample underwriting request.

Verify:

- Successful response
- Audit record generated
- Logs contain no unexpected errors

---

# Post-Incident Actions

Document:

- Timeline
- Root cause
- Recovery actions
- Lessons learned
- Monitoring improvements
- Required infrastructure changes

---

# Prevention

Recommendations:

- Configure deployment circuit breaker
- Enable ECS deployment rollback
- Review CPU and Memory sizing
- Tune health checks
- Improve observability
- Periodically validate deployment process

---

# References

- terraform/modules/ecs_cluster
- terraform/modules/ecs_service
- terraform/modules/alb
- docs/operations.md
- docs/security.md
