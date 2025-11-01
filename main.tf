provider "aws" {
  region = var.region
}

module "vpc" {
  source = "./modules/vpc-staging"

  region                     = var.region
  vpc_cidr_block             = "172.16.0.0/16"
  availability_zones         = ["us-east-2a", "us-east-2b"]
  public_subnet_cidr_blocks  = ["172.16.0.0/19", "172.16.32.0/19", "172.16.64.0/19", "172.16.96.0/19"]
  private_subnet_cidr_blocks = ["172.16.128.0/19", "172.16.160.0/19", "172.16.192.0/19", "172.16.224.0/19"]
}
