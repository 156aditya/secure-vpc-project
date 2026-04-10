##############################################################
# VARIABLES
##############################################################

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name prefix for all resources"
  type        = string
  default     = "secure-vpc"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Web Tier Subnets (Public)
variable "web_subnet_az1_cidr" {
  description = "CIDR for Web subnet in AZ-a"
  type        = string
  default     = "10.0.1.0/24"
}

variable "web_subnet_az2_cidr" {
  description = "CIDR for Web subnet in AZ-b"
  type        = string
  default     = "10.0.2.0/24"
}

# App Tier Subnets (Private)
variable "app_subnet_az1_cidr" {
  description = "CIDR for App subnet in AZ-a"
  type        = string
  default     = "10.0.3.0/24"
}

variable "app_subnet_az2_cidr" {
  description = "CIDR for App subnet in AZ-b"
  type        = string
  default     = "10.0.4.0/24"
}

# DB Tier Subnets (Private)
variable "db_subnet_az1_cidr" {
  description = "CIDR for DB subnet in AZ-a"
  type        = string
  default     = "10.0.5.0/24"
}

variable "db_subnet_az2_cidr" {
  description = "CIDR for DB subnet in AZ-b"
  type        = string
  default     = "10.0.6.0/24"
}

# EC2 Settings
variable "ami_id" {
  description = "Amazon Linux 2 AMI ID (ap-south-1)"
  type        = string
  default     = "ami-0f5ee92e2d63afc18"
}

variable "web_instance_type" {
  description = "EC2 instance type for Web tier"
  type        = string
  default     = "t2.micro"
}

variable "app_instance_type" {
  description = "EC2 instance type for App tier"
  type        = string
  default     = "t2.micro"
}

variable "db_instance_type" {
  description = "EC2 instance type for DB tier"
  type        = string
  default     = "t2.micro"
}
