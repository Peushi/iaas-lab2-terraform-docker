resource "docker_network" "frontend" {
  name     = "${var.project}-frontend"
  driver   = "bridge"
  internal = false

  ipam_config {
    subnet  = var.frontend_subnet
    gateway = cidrhost(var.frontend_subnet, 1)
  }

  labels {
    label = "project"
    value = var.project
  }
  labels {
    label = "tier"
    value = "frontend"
  }
}

resource "docker_network" "backend" {
  name     = "${var.project}-backend"
  driver   = "bridge"
  internal = true # no route to the Internet: like a private subnet without NAT

  ipam_config {
    subnet  = var.backend_subnet
    gateway = cidrhost(var.backend_subnet, 1)
  }

  labels {
    label = "project"
    value = var.project
  }
  labels {
    label = "tier"
    value = "backend"
  }
}
