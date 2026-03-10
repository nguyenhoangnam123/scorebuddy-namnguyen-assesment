variable "prefix" {
  description = "The prefix for the VM"
  type        = string
}

variable "subnet_id" {
  description = "The ID of the subnet to use for the VM"
  type        = string
}

variable "security_group_id" {
  description = "The ID of the security group to use for the VM"
  type        = string
}

variable "region" {
  description = "The region to use for the VM"
  type        = string
  default     = "us-east-1"
}

variable "tags" {
  description = "A map of tags to add to the VM"
  type        = map(string)
  default     = {}
}

variable "ami_id" {
  description = "The ID of the AMI to use for the VM"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "The type of the instance to use for the VM"
  type        = string
  default     = "t2.micro"
}

variable "enable_ssm" {
  description = "Whether to enable SSM for the VM"
  type        = bool
  default     = true
}

variable "associate_with_eip" {
  description = "Whether to associate an EIP with the VM"
  type        = bool
  default     = false
}

variable "eip_id" {
  description = "The ID of the EIP to associate with the VM"
  type        = string
  default     = null
}