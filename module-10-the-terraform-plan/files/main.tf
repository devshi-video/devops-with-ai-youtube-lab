# The servers of QuickCart, written as code.
# In this lab, each server is a container on your computer. With AWS, the file looks the same. Only the names of the resources are different.

terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.5.0"
    }
  }
}

variable "place" {
  description = "live or practice"
}

variable "port" {
  description = "The door of the shop on your computer"
  type        = number
}

variable "db_password" {
  sensitive = true
}

data "docker_image" "shop" {
  name = "quickcart:10"
}

data "docker_image" "database" {
  name = "quickcart-database:10"
}

resource "docker_network" "shop" {
  name = "quickcart-${var.place}"
}

# The server of the database. All orders are on its disk
resource "docker_container" "database" {
  name     = "quickcart-${var.place}-database"
  hostname = "server-1"
  image    = data.docker_image.database.id
  restart  = "unless-stopped"
  env      = ["POSTGRES_USER=quickcart", "POSTGRES_PASSWORD=${var.db_password}"]

  networks_advanced {
    name    = docker_network.shop.name
    aliases = ["db"]
  }
}

# The server of the shop
resource "docker_container" "shop" {
  name     = "quickcart-${var.place}-shop"
  hostname = "server-2"
  image    = data.docker_image.shop.id
  restart  = "unless-stopped"
  env      = ["DB_HOST=db", "DB_PASSWORD=${var.db_password}"]

  networks_advanced {
    name = docker_network.shop.name
  }

  ports {
    internal = 8000
    external = var.port
  }
}

output "shop_door" {
  value = var.port
}
