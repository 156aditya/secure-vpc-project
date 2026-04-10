##############################################################
# Secure 3-Tier AWS VPC Architecture
# Author: Aditya Girish Padhye
# Description: Multi-AZ 3-tier VPC with Web, App, and DB layers
##############################################################

terraform {
  required_version = ">= 1.3.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

##############################################################
# VPC
##############################################################
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = var.environment
    Project     = var.project_name
  }
}

##############################################################
# INTERNET GATEWAY
##############################################################
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "${var.project_name}-igw"
    Project = var.project_name
  }
}

##############################################################
# PUBLIC SUBNETS (Web Tier) — AZ-a and AZ-b
##############################################################
resource "aws_subnet" "web_az1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.web_subnet_az1_cidr
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.project_name}-web-subnet-az1"
    Tier    = "Web"
    Project = var.project_name
  }
}

resource "aws_subnet" "web_az2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.web_subnet_az2_cidr
  availability_zone       = "${var.aws_region}b"
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.project_name}-web-subnet-az2"
    Tier    = "Web"
    Project = var.project_name
  }
}

##############################################################
# PRIVATE SUBNETS (App Tier) — AZ-a and AZ-b
##############################################################
resource "aws_subnet" "app_az1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.app_subnet_az1_cidr
  availability_zone = "${var.aws_region}a"

  tags = {
    Name    = "${var.project_name}-app-subnet-az1"
    Tier    = "App"
    Project = var.project_name
  }
}

resource "aws_subnet" "app_az2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.app_subnet_az2_cidr
  availability_zone = "${var.aws_region}b"

  tags = {
    Name    = "${var.project_name}-app-subnet-az2"
    Tier    = "App"
    Project = var.project_name
  }
}

##############################################################
# PRIVATE SUBNETS (DB Tier) — AZ-a and AZ-b
##############################################################
resource "aws_subnet" "db_az1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.db_subnet_az1_cidr
  availability_zone = "${var.aws_region}a"

  tags = {
    Name    = "${var.project_name}-db-subnet-az1"
    Tier    = "DB"
    Project = var.project_name
  }
}

resource "aws_subnet" "db_az2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = var.db_subnet_az2_cidr
  availability_zone = "${var.aws_region}b"

  tags = {
    Name    = "${var.project_name}-db-subnet-az2"
    Tier    = "DB"
    Project = var.project_name
  }
}

##############################################################
# ELASTIC IP + NAT GATEWAY
##############################################################
resource "aws_eip" "nat_eip" {
  domain = "vpc"

  tags = {
    Name    = "${var.project_name}-nat-eip"
    Project = var.project_name
  }
}

resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat_eip.id
  subnet_id     = aws_subnet.web_az1.id

  tags = {
    Name    = "${var.project_name}-nat-gw"
    Project = var.project_name
  }

  depends_on = [aws_internet_gateway.igw]
}

##############################################################
# ROUTE TABLES
##############################################################

# Public Route Table — Web Tier
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name    = "${var.project_name}-public-rt"
    Project = var.project_name
  }
}

resource "aws_route_table_association" "web_az1_rta" {
  subnet_id      = aws_subnet.web_az1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "web_az2_rta" {
  subnet_id      = aws_subnet.web_az2.id
  route_table_id = aws_route_table.public_rt.id
}

# Private Route Table — App & DB Tiers (via NAT)
resource "aws_route_table" "private_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.nat_gw.id
  }

  tags = {
    Name    = "${var.project_name}-private-rt"
    Project = var.project_name
  }
}

resource "aws_route_table_association" "app_az1_rta" {
  subnet_id      = aws_subnet.app_az1.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "app_az2_rta" {
  subnet_id      = aws_subnet.app_az2.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "db_az1_rta" {
  subnet_id      = aws_subnet.db_az1.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "db_az2_rta" {
  subnet_id      = aws_subnet.db_az2.id
  route_table_id = aws_route_table.private_rt.id
}
