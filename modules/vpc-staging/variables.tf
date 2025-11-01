locals {
  availability_zone_count = 2
  public_subnets_per_az   = 2
  private_subnets_per_az  = 2
  public_subnet_count     = local.public_subnets_per_az * local.availability_zone_count
  private_subnet_count    = local.private_subnets_per_az * local.availability_zone_count
}

variable "region" {
  description = "The AWS region to deploy the VPC in"
  type        = string
  default     = null
}

variable "vpc_cidr_block" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = null
}

variable "availability_zones" {
  description = "Availability zones to use for the subnets"
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.availability_zones) == local.availability_zone_count
    error_message = "The 'availability_zones' variable must contain ${local.availability_zone_count} availability zone names."
  }
}

variable "public_subnet_cidr_blocks" {
  description = "List of CIDR blocks for the public subnets"
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.public_subnet_cidr_blocks) == local.public_subnet_count
    error_message = "The 'public_subnet_cidr_blocks' variable must contain exactly ${local.public_subnet_count} CIDR blocks."
  }
}

variable "private_subnet_cidr_blocks" {
  description = "List of CIDR blocks for the private subnets"
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.private_subnet_cidr_blocks) == local.private_subnet_count
    error_message = "The 'private_subnet_cidr_blocks' variable must contain exactly ${local.private_subnet_count} CIDR blocks."
  }
}

variable "endpoint_security_group_ids" {
  type        = list(string)
  description = "Optional security groups to attach to SSM interface endpoints"
  default     = []
}
