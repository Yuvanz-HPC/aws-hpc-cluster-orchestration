# Security group for the HPC head node

resource "aws_security_group" "head_node" {
  name        = "${var.project_name}-head-sg"
  description = "Security group for HPC head node"
  vpc_id      = aws_vpc.hpc.id

  tags = {
    Name = "${var.project_name}-head-sg"
  }
}

# Outbound HTTPS for AWS Systems Manager
# and secure package downloads

resource "aws_vpc_security_group_egress_rule" "head_https" {
  security_group_id = aws_security_group.head_node.id
  description       = "Allow outbound HTTPS"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

# Security group reserved for future EC2 workers

resource "aws_security_group" "compute_node" {
  name        = "${var.project_name}-compute-sg"
  description = "Security group for HPC compute nodes"
  vpc_id      = aws_vpc.hpc.id

  tags = {
    Name = "${var.project_name}-compute-sg"
  }
}
