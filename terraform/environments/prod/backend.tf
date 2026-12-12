terraform {
  backend "s3" {
    bucket       = "taskflow-terraform-state-269985663265-us-east-1"
    key          = "taskflow/prod/network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
