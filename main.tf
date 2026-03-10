locals {
  prefix = "scorebuddy-namnguyen"
}

##### Terraform remote state bucket
module "tf_state" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "~> 5.0"

  bucket = "${local.prefix}-tf-state"

  control_object_ownership = true

  force_destroy = true

  ignore_public_acls         = true
  block_public_acls          = true
  block_public_policy        = true
  restrict_public_buckets    = true
}


#### Networking
# a minimal vpc which has 1 public subnet, 1 private subnet, 1 internet gateway, 1 NAT gateway
####
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0.0"
  name    = "${local.prefix}-vpc"

  cidr               = "10.0.0.0/16"
  azs                = ["us-east-1a"]
  private_subnets    = ["10.0.1.0/24"]
  public_subnets     = ["10.0.3.0/24"]
  enable_nat_gateway = true
  single_nat_gateway = true
}

#### Security Groups
resource "aws_eip" "public_vm_eip" {
  domain = "vpc"
}

locals {
  security_group_config = [
    {
      name        = "public-vm-sg"
      description = "Security group for public VM"
      vpc_id      = module.vpc.vpc_id
      ingress_with_cidr_blocks = [
        {
          from_port   = 22
          to_port     = 22
          protocol    = "tcp"
          cidr_blocks = "0.0.0.0/0"
        }
      ]
      egress_with_cidr_blocks = [
        {
          from_port   = 0
          to_port     = 0
          protocol    = "-1"
          cidr_blocks = "0.0.0.0/0" # allow all traffic to internet
        }
      ]
    },
    {
      name        = "private-vm-sg"
      description = "Security group for private VM"
      vpc_id      = module.vpc.vpc_id
      egress_with_cidr_blocks = [
        {
          from_port   = 0
          to_port     = 0
          protocol    = "-1"
          cidr_blocks = "0.0.0.0/0" # allow all traffic to internet
        }
      ]
    }
  ]
}

module "security-group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.3.1"

  for_each = { for sg in local.security_group_config : sg.name => sg }

  name        = "${local.prefix}-${each.key}"
  description = each.value.description
  vpc_id      = module.vpc.vpc_id

  ingress_rules            = try(each.value.ingress_rules, [])
  ingress_cidr_blocks      = try(each.value.ingress_cidr_blocks, [])
  ingress_with_cidr_blocks = try(each.value.ingress_with_cidr_blocks, [])

  egress_rules            = try(each.value.egress_rules, [])
  egress_cidr_blocks      = try(each.value.egress_cidr_blocks, [])
  egress_with_cidr_blocks = try(each.value.egress_with_cidr_blocks, [])
}

#### Allow public vm to access private vm via ssh
resource "aws_vpc_security_group_ingress_rule" "public_vm_to_private_vm" {
  security_group_id = module.security-group["private-vm-sg"].security_group_id
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
  cidr_ipv4         = "${aws_eip.public_vm_eip.public_ip}/32"
}

#### VM
# public vm and private vm, including ami datasource, vm instances and eip associations
####
module "public-vm" {
  source             = "./modules/aws/vm"
  prefix             = local.prefix
  subnet_id          = module.vpc.public_subnets[0]
  security_group_id  = module.security-group["public-vm-sg"].security_group_id
  eip_id             = aws_eip.public_vm_eip.id
  associate_with_eip = true
}

module "private-vm" {
  source            = "./modules/aws/vm"
  prefix            = local.prefix
  subnet_id         = module.vpc.private_subnets[0]
  security_group_id = module.security-group["private-vm-sg"].security_group_id
}
