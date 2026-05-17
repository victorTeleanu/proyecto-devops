terraform {
    required_providers {
        docker = {
        source  = "kreuzwerker/docker"
        version = "~> 3.0.0"
        }
    }
    }

    # Conectar al Docker local a través del socket
    provider "docker" {
    host = "unix:///var/run/docker.sock"
    }

    # Descargar la imagen de Ubuntu 22.04
    resource "docker_image" "ubuntu" {
    name         = "ubuntu:22.04"
    keep_locally = true
    }

    # Crear el contenedor "Máquina Virtual"
    resource "docker_container" "ubuntu_vm" {
    image = docker_image.ubuntu.image_id
    name  = "ubuntu-devops"
    
    # Simulamos una VM: instalamos dependencias, creamos usuario y levantamos SSH
    command = [
        "sh", "-c",
        "apt-get update && apt-get install -y openssh-server python3 sudo && mkdir -p /var/run/sshd && useradd -rm -d /home/ubuntu -s /bin/bash -g root -G sudo -u 1000 ubuntu && echo 'ubuntu:ubuntu' | chpasswd && /usr/sbin/sshd -D"
    ]

    # Mapeamos puertos (Apache en 8081 para no chocar con el 8080 de Jenkins)
    ports {
        internal = 80
        external = 8081 
    }
    ports {
        internal = 9090
        external = 9090
    }
    ports {
        internal = 3000
        external = 3000
    }
    }

    output "vm_ip" {
    # Extraemos la IP interna para pasársela a Ansible
    value = docker_container.ubuntu_vm.network_data[0].ip_address
}