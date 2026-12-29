output "vpc_id" {
  description = "HPC VPC identifier"
  value       = aws_vpc.hpc.id
}

output "public_subnet_id" {
  description = "Head node subnet identifier"
  value       = aws_subnet.public.id
}

output "private_subnet_id" {
  description = "Compute node subnet identifier"
  value       = aws_subnet.private.id
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "head_security_group_id" {
  description = "Head node security group ID"
  value       = aws_security_group.head_node.id
}

output "compute_security_group_id" {
  description = "Compute node security group ID"
  value       = aws_security_group.compute_node.id
}

output "head_instance_profile" {
  description = "EC2 IAM instance profile"
  value       = aws_iam_instance_profile.head_node.name
}

output "head_node_instance_id" {
  description = "HPC head node EC2 instance ID"
  value       = aws_instance.head_node.id
}

output "head_node_private_ip" {
  description = "HPC head node private IP"
  value       = aws_instance.head_node.private_ip
}

output "head_node_public_ip" {
  description = "HPC head node public IP"
  value       = aws_instance.head_node.public_ip
}

output "ubuntu_ami_id" {
  description = "Selected Ubuntu AMI"
  value       = data.aws_ami.ubuntu.id
}
