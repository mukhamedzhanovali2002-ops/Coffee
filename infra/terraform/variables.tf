variable "project_name" {
  type        = string
  description = "Project name prefix"
  default     = "coffeehouse"
}

variable "aws_region" {
  type        = string
  description = "AWS region"
  default     = "eu-central-1"
}

variable "ami_id" {
  type        = string
  description = "Ubuntu AMI ID"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.medium"
}

variable "key_pair_name" {
  type        = string
  description = "EC2 key pair for SSH"
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "Allowed SSH source ranges"
  default     = ["0.0.0.0/0"]
}
