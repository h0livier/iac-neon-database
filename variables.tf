variable "project_name" {
  type        = string
  description = "Name of the Neon project"
}

variable "org_id" {
  type        = string
  description = "Neon organization ID"
}

variable "region_id" {
  type        = string
  default     = "aws-eu-central-1"
  description = "AWS region for the Neon project"
}

variable "databases" {
  type = list(object({
    environment = string
    name        = string
  }))
  default     = []
  description = "Optional list of databases to create in the Neon project"
}