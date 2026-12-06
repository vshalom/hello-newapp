variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "Availability zone whose default (public) subnet is used"
  type        = string
  default     = "us-east-1a"
}

variable "instance_name" {
  description = "Name tag of the EC2 instance"
  type        = string
  default     = "builder"
}

variable "instance_type" {
  description = "EC2 instance type. t3.micro is enough for Docker; use t3.medium or larger for Kubernetes and Argo CD"
  type        = string
  default     = "t3.micro"
}

variable "app_port" {
  description = "Port the application listens on (opened in the security group). Any port is fine"
  type        = number
  default     = 80
}

variable "allowed_cidr" {
  description = "CIDR that may reach the instance. Leave empty to use my current public IP (/32), detected at plan time"
  type        = string
  default     = ""
}
