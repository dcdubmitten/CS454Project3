# Project 3 - Reproducible Infrastructure with Terraform

**Course:** CS454

**Author:** Dom Williams

## What this project does

This project uses Terraform to create a local Docker environment for the same pounds-to-kilograms API from my earlier project. The API uses Redis to keep track of successful conversions. Terraform creates the Docker network, Redis container, Redis volume, and API container. Only the API is available from the computer. Redis is only available inside the private Docker network.

## Prerequisites

Install these programs:

1. **Docker Desktop** - https://www.docker.com/products/docker-desktop/
2. **Terraform CLI** - https://developer.hashicorp.com/terraform/install
3. **Visual Studio Code** - https://code.visualstudio.com/
4. **Git** - https://git-scm.com/downloads

Start Docker Desktop before running Terraform. No AWS or Azure account is needed.

This project does not require a separate Node.js or Redis installation to run the application. The API runs inside Docker. Node.js and npm are only needed on the host computer if you want to run the optional automated tests.

## Project files

- `main.tf` contains the Docker resources.
- `variables.tf` contains the input variables.
- `outputs.tf` displays the API URL.
- `terraform.tfvars.example` contains terraform variable values.
- `app/` contains the unchanged API source and Dockerfile from my earlier project.
- `architecture.md` contains the architecture diagram.
- `evidence/` is where I saved screenshots of command output and results.

## Setup

Open this project folder in VS Code. Open a terminal in VS Code using **Terminal > New Terminal**.

Run the following commands from the project folder.

### 1. Build the existing application image

```powershell
docker build -t conversion-app:1.0 ./app
```

This builds the existing application image. The application code was not changed for this project.

### 2. Initialize Terraform

```powershell
terraform init
```

This downloads the Docker provider.

### 3. Set up variables

Copy the example file to create your own variables file:

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

### 4. Format and validate

```powershell
terraform fmt
terraform validate
```

### 5. Preview the resources

```powershell
terraform plan
```

### 6. Create the environment

```powershell
terraform apply
```

Type `yes` when Terraform asks for confirmation.

Terraform creates the network, volume, Redis image/container, and API container.

### 7. See the API URL

```powershell
terraform output
```

The default endpoint is `http://localhost:8080`.

## Testing the API

Go to these in a browser:

http://localhost:8080/health
http://localhost:8080/convert?lbs=150
http://localhost:8080/stats

The health endpoint should return a status of `ok`. The conversion endpoint should return `68.039` kilograms for 150 pounds. The stats endpoint shows how many successful conversions have been stored in Redis.

Run the existing automated tests:

```powershell
cd app
npm install
npm test
cd ..
```

The test script checks the API at `http://localhost:8080`. It uses the existing test file from the earlier project.

## Part B - Change a variable

The host port is controlled by the `host_port` variable. First, the API uses port `8080`.

Open `terraform.tfvars` and change it to:

```hcl
host_port = 8081
app_image = "conversion-app:1.0"
```

Save the file. Then create a plan:

```powershell
terraform plan -out=controlled-change.tfplan
```

Apply the saved plan:

```powershell
terraform apply controlled-change.tfplan
```

Check the new endpoint:

```powershell
terraform output
http://localhost:8081/health
```

The new API endpoint should be `http://localhost:8081`.

The plan output shows whether Terraform updates or replaces the API container for this port change.

## Part C - State and persistence

### See the resources Terraform manages

```powershell
terraform state list
```

Terraform should list the Docker resources declared in the configuration, including the network, volume, Redis image, Redis container, and API container.

### Show that Redis data survives API replacement

Use the current port. If the port is still 8081, go to:

```powershell
http://localhost:8081/convert?lbs=150
http://localhost:8081/stats
```

Write down the conversion count returned by `/stats`.

Replace only the API container:

```powershell
terraform apply -replace=docker_container.app
```

Check the count again:

http://localhost:8081/stats

The conversion count should still be there because the Redis container and its named volume were not replaced.

I also tested replacing the Redis container itself. First, I recorded the conversion count using the stats endpoint. Then I replaced only the Redis container:

`terraform apply -replace=docker_container.redis`

After Terraform recreated Redis, I checked the stats endpoint again:

http://localhost:8081/stats

The conversion count remained at 8. This showed that the named Docker volume preserved the Redis data even when the Redis container was replaced.

### Configuration and state

The Terraform configuration is the set of `.tf` files that describes what I want Docker to create. Terraform state is Terraform's record of the resources it created and their current identifiers and settings.

If I manually change or remove a managed Docker resource, Terraform may notice that the real resource does not match its state/configuration. A later plan can show a change to correct the difference. It is better to make changes through Terraform.

### Manual Changes

I manually stopped the API container outside Terraform:

`docker stop project3-app`

Then I ran:

`terraform plan`

Terraform detected that the API container was no longer running and planned to recreate it. I applied the plan using:

`terraform apply`

The API container was recreated, and the health endpoint worked again. This demonstrated how Terraform can detect manual changes and restore resources to match the configuration.

## Part D - Engineering explanation

### Terraform and Docker Compose

Docker Compose uses a YAML file to describe and start containers. Terraform uses `.tf` files to describe resources and keeps a state file so it can compare the configuration with the resources that exist. Both can start the API and Redis locally. Terraform also provides a plan step to preview changes before applying them.

### Cloud concepts

- **Container workload:** The API and Redis containers are workloads running in Docker.
- **Network/subnet isolation:** The private Docker network lets the API communicate with Redis without publishing Redis to the host.
- **Persistent storage:** The named Docker volume stores Redis data outside the Redis container.
- **External endpoint:** The API's host port makes the HTTP service reachable from the computer.

### Possible cloud service mappings

- **AWS:** The API and Redis containers could run as Amazon ECS tasks/services. A private VPC network and an Amazon EBS volume are possible related infrastructure services.
- **Azure:** The containers could run with Azure Container Apps or Azure Container Instances, with an Azure virtual network for private communication and Azure managed disks for persistent storage.

These are examples of similar cloud concepts. This assignment only deploys locally and does not create cloud resources.

## Destroy and cleanup

When the tests and evidence are finished, remove the Terraform resources:

```powershell
terraform destroy
```

Type `yes` when asked.

Verify that the containers, network, and volume are gone:

```powershell
docker ps -a
docker network ls
docker volume ls
```

Terraform destroys the resources it manages, including the named Redis volume in this configuration. Removing the volume deletes the saved Redis data. The locally built application image is not managed by Terraform and may remain on the computer. Other Docker containers or volumes that are not managed by this Terraform configuration may still appear in the Docker listings. The project-specific Redis volume, project3-redis-data, should be removed.

The application image can be removed manually if desired:

```powershell
docker image rm conversion-app:1.0
```

## Versions used

Docker - version 29.9.3, build 5457199
Terraform - Terraform v1.17.2, on windows_amd64, provider registry.terraform.io/kreuzwerker/docker v3.6.2
Git - version 2.54.0.windows.1

## Evidence

Screenshots of terminal output and results are in `evidence/`.
