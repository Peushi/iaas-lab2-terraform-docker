locals {
  app_context = "${path.module}/../lab-ch4-docker/app"
  # Rebuild the app image only when a file of the build context changes.
  app_hash = sha1(join("", [for f in sort(fileset(local.app_context, "**")) : filesha1("${local.app_context}/${f}")]))
}

# ---------- Networks (module) ----------
module "networks" {
  source          = "./modules/networks"
  project         = var.project
  frontend_subnet = var.frontend_subnet
  backend_subnet  = var.backend_subnet
}

# ---------- Secret ----------
resource "random_password" "db" {
  length  = 24
  special = false
}

# ---------- Volume ----------
resource "docker_volume" "pgdata" {
  name = "${var.project}-pgdata"

  labels {
    label = "project"
    value = var.project
  }
}

# ---------- Images ----------
resource "docker_image" "postgres" {
  name         = var.postgres_image
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = true
}

resource "docker_image" "app" {
  name = "${var.project}-app:local"

  build {
    context = local.app_context
    label = {
      project = var.project
    }
  }

  triggers = {
    app_hash = local.app_hash
  }
}

# ---------- Containers ----------
resource "docker_container" "db" {
  name        = "${var.project}-db"
  image       = docker_image.postgres.image_id
  restart     = "unless-stopped"
  memory      = 512
  memory_swap = 1024

  env = [
    "POSTGRES_DB=notes",
    "POSTGRES_USER=notes",
    "POSTGRES_PASSWORD=${random_password.db.result}",
  ]

  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["db"]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U notes -d notes"]
    interval = "10s"
    timeout  = "3s"
    retries  = 5
  }

  labels {
    label = "project"
    value = var.project
  }
  labels {
    label = "role"
    value = "db"
  }
}

resource "docker_container" "app" {
  name        = "${var.project}-app"
  image       = docker_image.app.image_id
  restart     = "unless-stopped"
  memory      = 256
  memory_swap = 512

  env = [
    "DB_HOST=db",
    "DB_NAME=notes",
    "DB_USER=notes",
    "DB_PASSWORD=${random_password.db.result}",
    "PORT=${var.app_port}",
  ]

  # app talks to the proxy (frontend) AND to the database (backend)
  networks_advanced {
    name    = module.networks.frontend_name
    aliases = ["app"]
  }
  networks_advanced {
    name    = module.networks.backend_name
    aliases = ["app"]
  }

  labels {
    label = "project"
    value = var.project
  }
  labels {
    label = "role"
    value = "app"
  }

  depends_on = [docker_container.db]
}

resource "docker_container" "proxy" {
  name        = "${var.project}-proxy"
  image       = docker_image.nginx.image_id
  restart     = "unless-stopped"
  memory      = 128
  memory_swap = 256

  networks_advanced {
    name = module.networks.frontend_name
  }

  ports {
    internal = 80
    external = var.proxy_port
    ip       = var.proxy_bind_ip
  }

  # Nginx configuration rendered by Terraform and injected into the container
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/proxy/default.conf.tftpl", {
      app_name = "app"
      app_port = var.app_port
    })
  }

  labels {
    label = "project"
    value = var.project
  }
  labels {
    label = "role"
    value = "proxy"
  }

  depends_on = [docker_container.app]
}
