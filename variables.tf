variable "aws_region" {
  description = "AWS region for the deployment."
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Name prefix used for AWS resources."
  type        = string
  default     = "scalecentric"
}

variable "app_image_tag" {
  description = "Initial or current ECR image tag."
  type        = string
  default     = "latest"
}

variable "db_name" {
  description = "PostgreSQL database name."
  type        = string
  default     = "scalecentric"
}

variable "db_username" {
  description = "PostgreSQL administrator username."
  type        = string
  default     = "scalecentric"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GiB."
  type        = number
  default     = 20
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN for HTTPS on the load balancer."
  type        = string
  default     = ""
}

variable "app_base_url" {
  description = "Public HTTPS base URL used for Google OAuth callbacks."
  type        = string
  default     = ""
}

variable "app_hostname" {
  description = "Public DNS name for the application, for example dev.example.com."
  type        = string
  default     = ""
}

variable "route53_hosted_zone_id" {
  description = "Route 53 public hosted zone ID containing app_hostname. Leave empty to look up route53_hosted_zone_name."
  type        = string
  default     = ""
}

variable "route53_hosted_zone_name" {
  description = "Route 53 public hosted zone name containing app_hostname, for example dev.example.com."
  type        = string
  default     = ""
}

variable "basic_username" {
  description = "Username for optional password sign-in."
  type        = string
  default     = "admin"
}

variable "basic_password" {
  description = "Password for optional password sign-in. A random password is generated when omitted."
  type        = string
  default     = ""
  sensitive   = true
}

variable "google_oauth_secret_name" {
  description = "Existing Secrets Manager secret containing Google OAuth client_id and client_secret."
  type        = string
  default     = "dev/scalecentric/google/oauth"
}

variable "google_allowed_emails" {
  description = "Comma-separated Google email addresses allowed to sign in."
  type        = string
  default     = ""
}
