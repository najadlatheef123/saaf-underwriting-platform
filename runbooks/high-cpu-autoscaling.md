# Runbook: High CPU Utilization and ECS Auto Scaling

## Purpose

This runbook describes the operational procedure for investigating and responding to sustained high CPU utilization within the Amazon ECS Fargate service hosting the Saaf Underwriting Agent.

The objective is to maintain application responsiveness while determining whether the increased resource utilization represents expected demand or an underlying application or infrastructure issue.

---

# Impact

High CPU utilization may result in:

- Increased API response times
- Request timeouts
- ECS task throttling
- Failed health checks
- Increased HTTP 5XX responses
- Reduced throughput

Business impact may include:

- Slower underwriting processing
- Delayed borrower communications
- Increased operational support requests

---

# Detection

The issue is typically detected through CloudWatch alarms.

## CloudWatch Metrics

Monitor:

- ECS Service CPUUtilization
- ECS MemoryUtilization
- ALB RequestCount
- ALB TargetResponseTime
- HTTPCode_Target_5XX_Count

Typical alarm threshold:

```
CPU Utilization > 70%
for 5 consecutive minutes
```

---

# Initial Assessment

Determine:

- Is the increase affecting one task or all tasks?
- Is traffic volume higher than normal?
- Did the issue begin after a deployment?
- Is memory utilization also elevated?
- Has ECS Auto Scaling already triggered?

---

# Investigation

## Step 1

Review CloudWatch Dashboard.

Confirm:

- CPU trend
- Memory trend
- Request count
- Response latency
- Error rate

Determine whether increased CPU correlates with increased traffic.

---

## Step 2

Check ECS Service.

Verify:

- Desired Task Count
- Running Task Count
- Pending Task Count

Expected:

Auto Scaling should launch additional tasks if scaling thresholds are exceeded.

---

## Step 3

Verify Auto Scaling Activity.

Review:

- Recent scaling events
- Scaling policies
- Cooldown periods

Confirm that scaling actions are occurring successfully.

---

## Step 4

Inspect Application Logs.

Review CloudWatch Logs for:

- Infinite loops
- Long-running requests
- Excessive retries
- Database delays
- External API latency
- Exception spikes

---

## Step 5

Check Load Balancer.

Verify:

- Request distribution
- Healthy target count
- Target response time

Ensure traffic is being distributed evenly across healthy tasks.

---

## Step 6

Review Database Metrics.

High CPU within the application may actually originate from database contention.

Verify:

- Database CPU
- Active connections
- Slow queries
- Storage latency

---

# Recovery

Recovery depends on the identified cause.

---

## Scenario 1

Expected Traffic Increase

Action:

Allow ECS Auto Scaling to complete.

Expected outcome:

Additional tasks reduce CPU utilization.

---

## Scenario 2

Auto Scaling Did Not Trigger

Verify:

- Scaling policy
- CloudWatch alarm
- IAM permissions
- Service limits

Correct configuration before manually increasing desired task count.

---

## Scenario 3

Application Regression

If CPU increase began immediately after deployment:

- Roll back deployment
- Restore previous task definition
- Monitor recovery

---

## Scenario 4

Database Bottleneck

If database latency is responsible:

- Investigate long-running queries
- Review indexes
- Optimize connection pooling
- Increase database capacity if necessary

---

## Scenario 5

External Dependency Latency

Review:

- Anthropic API latency
- Amazon SES
- Amazon S3

High latency from downstream services can increase request processing time and CPU utilization.

---

# Verification

Confirm:

## ECS

- CPU utilization returns to normal range
- Desired Tasks = Running Tasks
- No task restarts

---

## CloudWatch

Verify:

- CPU alarm cleared
- Response time normalized
- Error rate reduced

---

## Application

Execute a representative underwriting request.

Expected result:

- Successful response
- Normal latency
- No application errors

---

# Scaling Strategy

Current configuration:

| Metric | Threshold |
|---------|-----------|
| CPU Utilization | 70% |
| Memory Utilization | 75% |

Scaling limits:

| Setting | Value |
|---------|------:|
| Minimum Tasks | 2 |
| Desired Tasks | 2 |
| Maximum Tasks | 10 |

Scaling occurs automatically based on CloudWatch metrics.

---

# Prevention

Recommended improvements:

- Tune CPU thresholds based on production metrics
- Monitor request latency in addition to CPU
- Profile application hotspots
- Optimize database queries
- Cache frequently accessed data where appropriate
- Periodically review scaling policies
- Load test before major releases

---

# Post-Incident Actions

Document:

- Root cause
- Peak CPU utilization
- Traffic levels
- Scaling actions
- Recovery timeline
- Opportunities for optimization

Review whether scaling thresholds or application performance should be adjusted.

---

# References

- terraform/modules/autoscaling
- terraform/modules/ecs_service
- terraform/modules/cloudwatch
- docs/operations.md
- docs/workload.md
