terraform {
  backend "s3" {
    bucket       = "cal-terraform-state-8675309-us-east-1"
    key          = "multi-vpc-networking/dev/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
