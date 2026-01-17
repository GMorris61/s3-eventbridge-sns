variable "bucket_name" {
  description = "Name of the S3 bucket for documentation"
  type        = string
  default     = "company-dep-docs"
}

variable "alert_email" {
  description = "Email address to subscribe to SNS topics"
  type        = string
}
