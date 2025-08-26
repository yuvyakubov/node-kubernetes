variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-2"
}

variable "log_retention_days" {
  description = "Number of days to retain CloudWatch logs"
  type        = number
  default     = 7
}

variable "alert_email" {
  description = "Email address for alerts"
  type        = string
  default     = ""
}

variable "autoscaling_group_name" {
  description = "Name of the autoscaling group to monitor"
  type        = string
}

variable "application_namespace" {
  description = "CloudWatch namespace for application metrics"
  type        = string
  default     = "NodeKubeApp"
}

variable "cpu_threshold" {
  description = "CPU utilization threshold for alerts (percentage)"
  type        = number
  default     = 80
}

variable "memory_threshold" {
  description = "Memory utilization threshold for alerts (percentage)"
  type        = number
  default     = 80
}

variable "error_threshold" {
  description = "Error count threshold for alerts"
  type        = number
  default     = 10
}

variable "request_rate_threshold" {
  description = "Request rate threshold for alerts (requests per 5 minutes)"
  type        = number
  default     = 1000
}
