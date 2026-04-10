# 🔐 Secure 3-Tier AWS VPC Architecture

**Author:** Aditya Girish Padhye  
**Tech Stack:** AWS VPC · EC2 · IAM · Security Groups · NACLs · NAT Gateway · ALB · Terraform

---

## 📌 Project Overview

A production-grade, **multi-AZ 3-tier VPC architecture** on AWS, built with Terraform (Infrastructure as Code). The architecture enforces strict **tier-based traffic isolation** using Security Groups and NACLs, implements **least-privilege IAM roles** per tier, and eliminates all direct public internet exposure for App and DB layers.

---

## 🏗️ Architecture

```
Internet
    │
    ▼
[ALB — Public]
    │  HTTP/HTTPS only
    ▼
┌─────────────────────────────┐
│     WEB TIER (Public)        │
│  EC2-Web-AZ1 | EC2-Web-AZ2  │
│  Subnet: 10.0.1.0/24        │
│          10.0.2.0/24        │
└────────────┬────────────────┘
             │ Port 8080 only
             ▼
┌─────────────────────────────┐
│     APP TIER (Private)       │
│  EC2-App-AZ1 | EC2-App-AZ2  │
│  Subnet: 10.0.3.0/24        │
│          10.0.4.0/24        │
└────────────┬────────────────┘
             │ Port 3306 only
             ▼
┌─────────────────────────────┐
│      DB TIER (Private)       │
│   EC2-DB-AZ1 | EC2-DB-AZ2   │
│  Subnet: 10.0.5.0/24        │
│          10.0.6.0/24        │
└─────────────────────────────┘
             │
         NAT Gateway (outbound only)
             │
          Internet
```

---

## ✅ Key Security Features

| Feature | Implementation |
|---|---|
| Tier isolation | Security Groups allow only tier-to-tier traffic |
| Subnet protection | NACLs enforce CIDR-level rules per subnet |
| No public DB/App exposure | Private subnets with no IGW route |
| Least-privilege IAM | Separate IAM role per tier with minimal permissions |
| Outbound-only internet | NAT Gateway for App/DB patching |
| Multi-AZ | 2 instances per tier across 2 AZs |

---

## 📁 File Structure

```
secure-vpc-project/
├── terraform/
│   ├── main.tf              # VPC, Subnets, IGW, NAT, Route Tables
│   ├── security_groups.tf   # SGs and NACLs for all 3 tiers
│   ├── ec2_iam.tf           # EC2 instances, IAM roles, ALB
│   ├── variables.tf         # All configurable variables
│   └── outputs.tf           # Useful resource outputs
├── scripts/
│   └── verify_connectivity.sh  # Post-deploy validation script
├── diagrams/
│   └── architecture.png     # Architecture diagram
└── README.md
```

---

## 🚀 How to Deploy

### Prerequisites
- AWS CLI configured (`aws configure`)
- Terraform >= 1.3.0 installed

### Steps

```bash
# 1. Clone the repo
git clone https://github.com/156aditya/secure-vpc-project.git
cd secure-vpc-project/terraform

# 2. Initialize Terraform
terraform init

# 3. Preview changes
terraform plan

# 4. Deploy
terraform apply

# 5. Get ALB DNS
terraform output alb_dns_name
```

### Destroy (to avoid AWS charges)
```bash
terraform destroy
```

---

## 🔒 CIDR & Subnet Plan

| Subnet | CIDR | Type | Tier |
|---|---|---|---|
| web-az1 | 10.0.1.0/24 | Public | Web |
| web-az2 | 10.0.2.0/24 | Public | Web |
| app-az1 | 10.0.3.0/24 | Private | App |
| app-az2 | 10.0.4.0/24 | Private | App |
| db-az1  | 10.0.5.0/24 | Private | DB |
| db-az2  | 10.0.6.0/24 | Private | DB |

---

## 📊 Resources Created

- 1 VPC (10.0.0.0/16)
- 6 Subnets (2 per tier, across 2 AZs)
- 1 Internet Gateway
- 1 NAT Gateway + Elastic IP
- 2 Route Tables (public + private)
- 4 Security Groups (ALB, Web, App, DB)
- 3 NACLs (Web, App, DB)
- 6 EC2 Instances (t2.micro)
- 3 IAM Roles + Instance Profiles
- 1 Application Load Balancer
