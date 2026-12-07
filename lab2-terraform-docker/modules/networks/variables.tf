variable "project" {
  description = "Project name used as prefix and label."
  type        = string
}

variable "frontend_subnet" {
  description = "Subnet of the frontend network."
  type        = string
}

variable "backend_subnet" {
  description = "Subnet of the internal backend network."
  type        = string
}
