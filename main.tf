terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.6.0"
    }
  }
}

provider "docker" {}

# Create a private network for the API and Redis.
resource "docker_network" "app_network" {
  name = "project3-app-network"
}

# Create a named volume so Redis data is stored outside its container.
resource "docker_volume" "redis_data" {
  name = "project3-redis-data"
}

# Download a specific Redis version.
resource "docker_image" "redis_image" {
  name         = "redis:7.4.11-alpine"
  keep_locally = true
}

# Start Redis without publishing its port to the host.
resource "docker_container" "redis" {
  name  = "project3-redis"
  image = docker_image.redis_image.image_id

  command = ["redis-server", "--appendonly", "yes"]

  networks_advanced {
    name = docker_network.app_network.name
  }

  mounts {
    target = "/data"
    source = docker_volume.redis_data.name
    type   = "volume"
  }
}

# Start the existing API and connect it to Redis by container name.
resource "docker_container" "app" {
  name  = "project3-app"
  image = var.app_image

  env = [
    "PORT=8080",
    "REDIS_HOST=project3-redis",
    "REDIS_PORT=6379"
  ]

  ports {
    internal = 8080
    external = var.host_port
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.app_network.name
  }

  depends_on = [docker_container.redis]
}
