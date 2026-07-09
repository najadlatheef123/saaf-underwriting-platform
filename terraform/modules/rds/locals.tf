locals {
  common_tags = merge(
    var.tags,
    {
      Module = "rds"
    }
  )

  database_url = "postgresql+psycopg://${var.master_username}:${random_password.master.result}@${aws_db_instance.this.address}:${aws_db_instance.this.port}/${var.database_name}"
}
