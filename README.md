# Alexa Car Integration

This is the backend for an Alexa skill letting me control my Renault car. The lambda function triggered by Alexa updates IoT thing documents, and a backend process I run on a server at home monitors these IoT things and invokes the Renault API to apply settings to the car.

## Python environment

The project is managed with uv. `.python-version` pins Python 3.12, and `uv.lock` pins every dependency.

- `uv sync` creates `.venv` with the runtime and dev dependencies.
- `uv sync --no-dev` matches what the Docker image installs.
- `uv run python -m car_iot` runs the home-server process (it needs `RENAULT_USERNAME`, `RENAULT_PASSWORD` and `RENAULT_REGISTRATION` set, and the certificates in the working directory).
- `uv add <package>` / `uv remove <package>` change dependencies, and update `uv.lock`.
- `uv add --group lambda <package>` adds a dependency to the Lambda zip.

Docker builds use the same lock: `docker build -t car-iot .`

## Layout

- `infra/`: Terraform for the IoT Thing, device certificate and policy, Lambda, IAM role and Alexa invoke permission.
- `lambda/`: the Alexa-facing Lambda. `make -C lambda` builds the zip; Terraform deploys it.
- `skill/`: the Alexa skill manifest and interaction model, deployed with the ask CLI.
- `car_iot/`: the home-server process that applies settings to the car.

## Prerequisites
* [uv](https://docs.astral.sh/uv/)
* Terraform 1.6+
* aws-cli
* ask-cli, initialised with an AWS access token

## Deploying

1. Create an Alexa Skill in the developer console to get a skill ID.

2. Configure and initialise terraform:

       cd infra
       cp terraform.tfvars.example terraform.tfvars   # fill in alexa_skill_id
       terraform init
       cd ..

3. `make plan`, then `make deploy`. Terraform writes `thing.crt` and `thing-private.pem.key` to the repo root.
   
4. `make root-ca` to get the Amazon Root CA file

## Deploying the IoT service

1. Copy `thing.crt`, `thing-private.pem.key` and `AmazonRootCA1.pem` to the server
2. Build the Docker image; the simplest way is just to clone this repo on the server, but you can build it remotely and push to a repository too.

Terraform state keeps the private key, so consider this state sensitive. If the key files are lost, run `terraform taint aws_iot_certificate.device` and apply again, then copy the new files to the server.
