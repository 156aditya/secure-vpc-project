##############################################################
# OUTPUTS
##############################################################

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.web_alb.dns_name
}

output "web_subnet_ids" {
  description = "Public Web tier subnet IDs"
  value       = [aws_subnet.web_az1.id, aws_subnet.web_az2.id]
}

output "app_subnet_ids" {
  description = "Private App tier subnet IDs"
  value       = [aws_subnet.app_az1.id, aws_subnet.app_az2.id]
}

output "db_subnet_ids" {
  description = "Private DB tier subnet IDs"
  value       = [aws_subnet.db_az1.id, aws_subnet.db_az2.id]
}

output "nat_gateway_ip" {
  description = "Public IP of NAT Gateway"
  value       = aws_eip.nat_eip.public_ip
}

output "web_ec2_ids" {
  description = "Web tier EC2 instance IDs"
  value       = [aws_instance.web_az1.id, aws_instance.web_az2.id]
}

output "app_ec2_ids" {
  description = "App tier EC2 instance IDs"
  value       = [aws_instance.app_az1.id, aws_instance.app_az2.id]
}

output "db_ec2_ids" {
  description = "DB tier EC2 instance IDs"
  value       = [aws_instance.db_az1.id, aws_instance.db_az2.id]
}
