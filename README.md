# Alexa Car Integration

This is the backend for an Alexa skill letting me control my Renault car. The lambda function
triggered by Alexa updates IoT thing documents, and a backend process I run on a server at home
monitors these IoT things and invokes the Renault API to apply settings to the car.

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

## Deploying

Prerequisites: [uv](https://docs.astral.sh/uv/), Terraform 1.6+, the AWS CLI with credentials for account 188024963716, and the ask CLI (`npm install -g ask-cli`, then `ask init` once to log in).

1. First time only, import the existing AWS resources (state is created here):

       cd infra
       cp terraform.tfvars.example terraform.tfvars   # fill in alexa_skill_id
       terraform init
       terraform import aws_iot_thing.car_heater car_heater
       terraform import aws_iot_policy.device car_heater-device        # if it already exists
       terraform import aws_iam_role.lambda alexa-renault-car-bridge-role
       terraform import aws_lambda_function.bridge alexa-renault-car-bridge
       cd ..

2. Export the live skill into `skill/` (first time, and after console changes):

       python3 skill/export.py <skill-id> en-GB

3. `make plan`, then `make deploy`. Terraform writes `thing.crt` and `thing-private.pem.key` to the repo root.

## Cutover to the new device certificate

The first apply creates a new certificate, so the home server needs the new files.

1. Copy `thing.crt`, `thing-private.pem.key` and `AmazonRootCA1.pem` to the server, replacing the old `thing.crt` and key.
2. Restart the car_iot process and check that it connects and reports its shadow state.
3. Deactivate and detach the old certificate (use its ID from the IoT console):

       aws iot detach-thing-principal --thing-name car_heater --principal <old-cert-arn>
       aws iot update-certificate --certificate-id <old-cert-id> --new-status INACTIVE

Terraform state keeps the new key. If the key files are lost, run `terraform taint aws_iot_certificate.device` and apply again, then copy the new files to the server.
