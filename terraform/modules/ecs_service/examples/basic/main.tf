module "ecs_service" {
  source = "../../"

  name_prefix  = "saaf-example"
  service_name = "saaf-example-underwriting-agent"

  cluster_arn = "arn:aws:ecs:us-east-1:123456789012:cluster/saaf-example-cluster"

  subnet_ids = [
    "subnet-0123456789abcdef0",
    "subnet-0fedcba9876543210",
  ]

  security_group_ids = [
    "sg-0123456789abcdef0",
  ]

  target_group_arn = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/saaf-example-tg/0000000000000000"

  task_execution_role_arn = "arn:aws:iam::123456789012:role/saaf-example-ecs-task-execution"
  task_role_arn           = "arn:aws:iam::123456789012:role/saaf-example-ecs-task"

  container_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/saaf-underwriting-agent:latest"
  log_group_name  = "/saaf-example/ecs"

  desired_count = 1

  tags = {
    Environment = "example"
  }
}
