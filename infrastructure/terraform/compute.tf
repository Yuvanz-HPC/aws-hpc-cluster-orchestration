# Discover the latest official Ubuntu 24.04 LTS AMI

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# HPC head node

resource "aws_instance" "head_node" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  subnet_id = aws_subnet.public.id

  vpc_security_group_ids = [
    aws_security_group.head_node.id
  ]

  associate_public_ip_address = true

  iam_instance_profile = aws_iam_instance_profile.head_node.name

  # Require secure instance metadata access

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  # Encrypted root storage

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  # Prevent surplus CPU credit charges

  credit_specification {
    cpu_credits = "standard"
  }

  monitoring = false

  tags = {
    Name = "${var.project_name}-head-node"
    Role = "HPC-Head"
  }

  depends_on = [
    aws_iam_role_policy_attachment.ssm
  ]
}
