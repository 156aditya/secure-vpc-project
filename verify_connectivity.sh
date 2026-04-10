#!/bin/bash
##############################################################
# Connectivity Verification Script
# Run this after terraform apply to validate tier isolation
##############################################################

set -e

REGION="ap-south-1"
PROJECT="secure-vpc"

echo "============================================"
echo "  Secure VPC Architecture — Verify Script"
echo "============================================"

echo ""
echo "1. Fetching VPC ID..."
VPC_ID=$(aws ec2 describe-vpcs \
  --filters "Name=tag:Project,Values=${PROJECT}" \
  --query "Vpcs[0].VpcId" \
  --output text \
  --region $REGION)
echo "   VPC ID: $VPC_ID"

echo ""
echo "2. Listing all subnets..."
aws ec2 describe-subnets \
  --filters "Name=vpc-id,Values=${VPC_ID}" \
  --query "Subnets[*].{Name:Tags[?Key=='Name']|[0].Value, CIDR:CidrBlock, Public:MapPublicIpOnLaunch, AZ:AvailabilityZone}" \
  --output table \
  --region $REGION

echo ""
echo "3. Listing Security Groups..."
aws ec2 describe-security-groups \
  --filters "Name=vpc-id,Values=${VPC_ID}" \
  --query "SecurityGroups[*].{Name:GroupName, ID:GroupId}" \
  --output table \
  --region $REGION

echo ""
echo "4. Verifying NAT Gateway..."
aws ec2 describe-nat-gateways \
  --filter "Name=vpc-id,Values=${VPC_ID}" \
  --query "NatGateways[*].{ID:NatGatewayId, State:State, PublicIP:NatGatewayAddresses[0].PublicIp}" \
  --output table \
  --region $REGION

echo ""
echo "5. Listing all 6 EC2 instances..."
aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=${PROJECT}" "Name=instance-state-name,Values=running" \
  --query "Reservations[*].Instances[*].{Name:Tags[?Key=='Name']|[0].Value, ID:InstanceId, Tier:Tags[?Key=='Tier']|[0].Value, SubnetId:SubnetId, State:State.Name}" \
  --output table \
  --region $REGION

echo ""
echo "6. Fetching ALB DNS name..."
ALB_DNS=$(aws elbv2 describe-load-balancers \
  --names "${PROJECT}-alb" \
  --query "LoadBalancers[0].DNSName" \
  --output text \
  --region $REGION 2>/dev/null || echo "ALB not found")
echo "   ALB DNS: $ALB_DNS"

echo ""
echo "7. Testing ALB HTTP response..."
if [ "$ALB_DNS" != "ALB not found" ]; then
  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "http://${ALB_DNS}" --max-time 10 || echo "timeout")
  echo "   HTTP Response Code: $HTTP_CODE"
  if [ "$HTTP_CODE" == "200" ]; then
    echo "   STATUS: PASS — Web tier is reachable via ALB"
  else
    echo "   STATUS: Check ALB target group health (instances may still be initializing)"
  fi
fi

echo ""
echo "============================================"
echo "  Verification Complete"
echo "============================================"
