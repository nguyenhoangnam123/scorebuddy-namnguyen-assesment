locals {
    default_tags = merge(var.tags, {
        Region = var.region
    })
}

# Get latest Amazon Linux 2023 AMI if not provided
data "aws_ami" "amazon_linux_2023" {
  count = var.ami_id == null ? 1 : 0

  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Get current AWS account ID
data "aws_caller_identity" "current" {}

# IAM Role for Bastion (SSM, Secrets Manager, RDS access)
resource "aws_iam_role" "bastion" {
  name = "${var.prefix}-bastion-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = merge(
    {
      Name        = "${var.prefix}-bastion-role"
    },
    local.default_tags
  )
}

# Attach AWS managed policy for SSM (includes all SSM permissions needed)
resource "aws_iam_role_policy_attachment" "bastion_ssm" {
  count = var.enable_ssm ? 1 : 0
  role       = aws_iam_role.bastion.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "bastion" {
  name = "${var.prefix}-bastion-profile"
  role = aws_iam_role.bastion.name

  tags = merge(
    {
      Name        = "${var.prefix}-bastion-profile"
    },
    local.default_tags
  )
}

# Bastion EC2 Instance
resource "aws_instance" "bastion" {
  ami           = var.ami_id != null ? var.ami_id : data.aws_ami.amazon_linux_2023[0].id
  instance_type = var.instance_type
  subnet_id     = var.subnet_id

  vpc_security_group_ids = [
    var.security_group_id
  ]

  iam_instance_profile = aws_iam_instance_profile.bastion.name

  # Disable public IP assignment - bastion will use SSM via VPC endpoints
  associate_public_ip_address = false


  tags = merge(
    {
      Name        = "${var.prefix}-bastion"
    },
    local.default_tags
  )

  # Ignore AMI changes to prevent replacement when new AMI is released
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [ami]
  }
}


resource "aws_eip_association" "bastion" {
  count = var.associate_with_eip ? 1 : 0
  instance_id   = aws_instance.bastion.id
  allocation_id = var.eip_id
}
