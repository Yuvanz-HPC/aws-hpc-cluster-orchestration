# EC2 trust policy

data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# IAM role for the HPC head node

resource "aws_iam_role" "head_node" {
  name               = "${var.project_name}-head-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json
}

# Allow secure Systems Manager access

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.head_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Attach the IAM role to EC2

resource "aws_iam_instance_profile" "head_node" {
  name = "${var.project_name}-head-profile"
  role = aws_iam_role.head_node.name
}
