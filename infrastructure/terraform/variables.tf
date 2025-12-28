variable "aws_region" {
  description = "AWS Region to deploy to"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment (staging, production)"
  type        = string
  default     = "staging"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.1.0.0/16"
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "db_instance_class" {
  description = "RDS Instance Class"
  type        = string
  default     = "db.t4g.large"
}

variable "redis_node_type" {
  description = "ElastiCache Redis Node Type"
  type        = string
  default     = "cache.t4g.medium"
}

variable "app_name" {
  description = "Application Name"
  type        = string
  default     = "rappit-core"
}

variable "domain_name" {
  description = "Domain name for the application"
  type        = string
  default     = "staging.rappit.com"
}
