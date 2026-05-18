# Proyecto DevOps: Automatización CI/CD con Terraform, Ansible, Docker y Jenkins

Este proyecto implementa la automatización de extremo a extremo para el aprovisionamiento y configuración de una infraestructura. Utiliza un enfoque de Infraestructura como Código (IaC) orquestado completamente desde un Pipeline de Jenkins mediante el uso de contenedores Docker.

## Estructura del Proyecto

```text
.
├── ansible/
│   ├── index.html                  # Landing page personalizada servida por Apache
│   ├── inventory.ini               # Inventario que apunta a la IP dinámica de la "VM"
│   └── playbook.yml                # Instala y configura Apache2, Prometheus, Grafana y Node Exporter
├── docker/
│   ├── Dockerfile.ansible          # Imagen con Ansible para ejecutar el playbook de forma aislada
│   └── Dockerfile.terraform        # Imagen con Terraform para ejecutar el aprovisionamiento
├── terraform/
│   ├── main.tf                     # Código de Terraform para desplegar el contenedor Ubuntu
│   └── .terraform.lock.hcl         # Bloqueo de versiones del proveedor de Docker
├── .gitignore                      # Excluye del repositorio estados de Terraform y archivos temporales
├── docker-compose.yml              # Levanta el servicio de Jenkins con soporte Docker-in-Docker
├── Dockerfile.jenkins              # Imagen de Jenkins personalizada con el cliente de Docker instalado
└── Jenkinsfile                     # Pipeline declarativo que automatiza todo el flujo de CI/CD
```

## Tecnologías utilizadas

* **Jenkins:** Orquestador principal del pipeline CI/CD.
* **Terraform:** Herramienta de aprovisionamiento de infraestructura.
* **Ansible:** Gestión de la configuración y despliegue de servicios.
* **Docker:** Se utiliza tanto para levantar el nodo maestro de Jenkins como para aprovisionar contenedores que actúan como herramientas de despliegue y simuladores de máquinas virtuales.
* **Prometheus & Grafana:** Stack de monitorización y visualización.
* **Apache2:** Servidor web para alojar nuestra aplicación.

## Explicación de ficheros

### 1. Orquestación y CI/CD
* **`docker-compose.yml` & `Dockerfile.jenkins`**: Despliegan el servidor Jenkins. Se utiliza un volumen de socket (`/var/run/docker.sock`) para permitir a Jenkins ejecutar comandos Docker internos (Docker-in-Docker), necesario para ejecutar el pipeline.
* **`Jenkinsfile`**: Define el pipeline declarativo. Sus etapas son:
    1.  *Preparar herramientas:* Construye las imágenes Docker de Terraform y Ansible.
    2.  *Terraform Apply:* Inicializa y aplica el código de Terraform para levantar la infraestructura, guardando la IP resultante.
    3.  *Wait for SSH:* Pausa de 20 segundos para permitir que el contenedor Ubuntu levante el servicio SSH.
    4.  *Ansible Deploy:* Inyecta la IP dinámica en el inventario y ejecuta el playbook para instalar los servicios.
    5.  *Verificación final:* Comprueba mediante peticiones HTTP que los servicios (Apache, Prometheus, Grafana) están respondiendo correctamente.

### 2. Aprovisionamiento de infraestructura
* **`main.tf`**: Utiliza el proveedor de Docker para crear una infraestructura simulada. Descarga una imagen de `ubuntu:22.04`, crea un contenedor y preinstala el servicio SSH y Python (requisitos para Ansible). Expone los puertos `8081` (Apache), `9090` (Prometheus) y `3000` (Grafana).

### 3. Gestión de la configuración
* **`playbook.yml`**: Configura la VM generada por Terraform. Instala Apache, dependencias, Prometheus, Grafana y Node Exporter. También reinicia los servicios tras la configuración.
* **`inventory.ini`**: Contiene la definición de los hosts. La dirección IP se actualiza dinámicamente durante el pipeline usando un comando `sed`.
* **`index.html`**: Una página web estática personalizada ("DevOps de Victor") que se copia al directorio raíz de Apache en el despliegue.

### 4. Herramientas contenerizadas
* **`Dockerfile.terraform` & `Dockerfile.ansible`**: Evitan la necesidad de instalar Terraform y Ansible en el host o directamente dentro de Jenkins. En su lugar, el pipeline construye estas imágenes para ejecutar los comandos (`terraform apply`, `ansible-playbook`) y mueren al terminar su tarea.

## Cómo ejecutar el proyecto

1. Clona este repositorio.
2. Levanta el servidor Jenkins ejecutando:
   ```bash
   docker-compose up -d --build
   ```
3. Accede a Jenkins en [http://localhost:8080](http://localhost:8080) (la contraseña inicial se encuentra en los logs del contenedor).
4. Crea un nuevo Pipeline apuntando a este repositorio (o directamente a tu Jenkinsfile local si usas volúmenes inyectados).
5. Ejecuta el Pipeline ("Build Now") y observa cómo se aprovisiona y configura toda la infraestructura de forma automática.

## Accesos tras el despliegue

Una vez el pipeline finalice con estado `"SUCCESS"`, los servicios estarán expuestos en los siguientes puertos de tu máquina local:

* **Página Web (Apache):** [http://localhost:8081](http://localhost:8081)
* **Prometheus:** [http://localhost:9090](http://localhost:9090)
* **Grafana:** [http://localhost:3000](http://localhost:3000)

## Ejemplo de un despliegue
A continuación se muestra el proceso de configuración, ejecución y resultado final del proyecto basándonos en el entorno desplegado:

### Fase 1: Configuración inicial de Jenkins

1. **Desbloqueo del orquestador:** Obtención de la contraseña inicial consultando los logs del contenedor de Jenkins.
   ![Desbloqueo de Jenkins](./assets/1.png)

2. **Instalación de dependencias:** Selección e instalación de los plugins sugeridos por la comunidad.
   ![Selección de plugins](./assets/2.png)
   ![Instalación de plugins](./assets/3.png)

3. **Configuración de acceso:** Creación del usuario administrador principal del sistema.
   ![Creación de usuario](./assets/4.png)

4. **URL de la instancia:** Confirmación de la ruta de acceso al servidor.
   ![Configuración de instancia](./assets/5.png)

### Fase 2: Creación del Pipeline CI/CD

5. **Nueva tarea:** Creación de un nuevo proyecto de tipo "Pipeline" llamado `practica-DevOps`.
   ![Creación del Pipeline](./assets/6.png)

6. **Definición del flujo:** Configuración del script del pipeline (el contenido de nuestro `Jenkinsfile`) que orquestará Terraform, Ansible y Docker.
   ![Configuración del script](./assets/7.png)

### Fase 3: Resultados y monitorización

7. **Despliegue exitoso (Apache):** Verificación de que la infraestructura se ha aprovisionado y la página web se está sirviendo correctamente.
   ![Página web en Apache](./assets/8.png)

8. **Configuración de métricas:** Integración de Prometheus (`http://localhost:9090`) como origen de datos (Data Source) dentro de Grafana.
   ![Data source en Grafana](./assets/9.png)

9. **Observabilidad (Grafana):** Visualización del estado del servidor (CPU, memoria, tráfico de red) a través de un Dashboard alimentado por Node Exporter.
   ![Dashboard de Grafana](./assets/10.png)