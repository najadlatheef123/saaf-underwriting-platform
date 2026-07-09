module "autoscaling" {
  source = "../../"

  name_prefix  = "saaf-example"
  cluster_name = "saaf-example-cluster"
  service_name = "saaf-example-underwriting-agent"

  min_capacity = 1
  max_capacity = 4

  tags = {
    Environment = "example"
  }
}
