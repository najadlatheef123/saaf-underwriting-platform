module "ecs_cluster" {
  source = "../../"

  name_prefix  = "saaf-example"
  cluster_name = "saaf-example-cluster"

  enable_container_insights = true

  tags = {
    Environment = "example"
  }
}
