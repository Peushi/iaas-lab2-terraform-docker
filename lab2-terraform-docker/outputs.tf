output "url_vm" {
  description = "URL to test from the VM."
  value       = "http://localhost:${var.proxy_port}/"
}

output "url_host" {
  description = "URL to test from the laptop (host-only network)."
  value       = "http://${var.host_ip}:${var.proxy_port}/"
}

output "networks" {
  description = "Docker networks created by the module."
  value = {
    frontend = module.networks.frontend_name
    backend  = module.networks.backend_name
  }
}

output "volume" {
  description = "Persistent volume of PostgreSQL."
  value       = docker_volume.pgdata.name
}

output "containers" {
  description = "Names of the containers."
  value       = [docker_container.proxy.name, docker_container.app.name, docker_container.db.name]
}

output "db_password" {
  description = "Generated database password (hidden in the CLI, but stored in the state)."
  value       = random_password.db.result
  sensitive   = true
}
