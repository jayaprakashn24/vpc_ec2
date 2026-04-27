# EC2 Instance ID
output "ec2_instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.ec2.id
}

# VPC ID
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.vpc1.id
}

# Public IP
output "ec2_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.ec2.public_ip
}

# AMI ID
output "ami_id" {
  description = "AMI ID used by the EC2 instance"
  value       = aws_instance.ec2.ami
}