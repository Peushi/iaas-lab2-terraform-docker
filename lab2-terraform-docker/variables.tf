variable "docker_host" {
  description = "Docker daemon used by the provider."
  type        = string
  default     = "unix:///var/run/docker.sock"

  validation {
    condition     = can(regex("^(unix|ssh|tcp)://", var.docker_host))
    error_message = "docker_host must start with unix://, ssh:// or tcp://."
  }
}

variable "project" {
  description = "Project name: prefix of every object and value of the 'project' label."
  type        = string
  default     = "notes"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,15}$", var.project))
    error_message = "project must be 3-16 characters: lowercase letters, digits and '-', starting with a letter."
  }
}

variable "frontend_subnet" {
  description = "Subnet of the frontend (public-like) Docker network."
  type        = string
  default     = "172.30.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.frontend_subnet))
    error_message = "frontend_subnet must be a valid IPv4 CIDR, for example 172.30.1.0/24."
  }
}

variable "backend_subnet" {
  description = "Subnet of the backend (internal) Docker network."
  type        = string
  default     = "172.30.2.0/24"

  validation {
    condition     = can(cidrnetmask(var.backend_subnet))
    error_message = "backend_subnet must be a valid IPv4 CIDR, for example 172.30.2.0/24."
  }
}

variable "proxy_port" {
  description = "Port published on the VM for the Nginx proxy."
  type        = number
  default     = 8080

  validation {
    condition     = var.proxy_port >= 1024 && var.proxy_port <= 65535
    error_message = "proxy_port must be between 1024 and 65535 (no privileged port)."
  }
}

variable "proxy_bind_ip" {
  description = "Address the proxy port is published on (0.0.0.0 = reachable from the host, 127.0.0.1 = VM only)."
  type        = string
  default     = "0.0.0.0"

  validation {
    condition     = can(cidrhost("${var.proxy_bind_ip}/32", 0))
    error_message = "proxy_bind_ip must be an IPv4 address."
  }
}

variable "host_ip" {
  description = "Host-only address of the dockerhost VM (used in the outputs)."
  type        = string
  default     = "192.168.56.20"
}

variable "postgres_image" {
  description = "PostgreSQL image with a pinned tag."
  type        = string
  default     = "postgres:16-alpine"

  validation {
    condition     = !endswith(var.postgres_image, ":latest") && length(split(":", var.postgres_image)) == 2
    error_message = "postgres_image must use a pinned tag (not latest)."
  }
}

variable "nginx_image" {
  description = "Nginx image with a pinned tag."
  type        = string
  default     = "nginx:1.27-alpine"

  validation {
    condition     = !endswith(var.nginx_image, ":latest") && length(split(":", var.nginx_image)) == 2
    error_message = "nginx_image must use a pinned tag (not latest)."
  }
}

variable "app_port" {
  description = "Port the Notes app listens on inside its container."
  type        = number
  default     = 5000
}
