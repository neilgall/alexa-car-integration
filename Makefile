# Top-level entry points. Run from the repo root.
#   make plan      - show what Terraform would change
#   make deploy    - build the Lambda, apply Terraform, deploy the skill metadata
#   make skill     - deploy only the Alexa skill manifest and interaction model
#   make root-ca   - download AmazonRootCA1.pem if it is missing

LAMBDA_ZIP := lambda/build/lambda_function.zip
export PATH := $(HOME)/.local/bin:$(PATH)

.PHONY: deploy plan skill lambda root-ca clean

lambda:
	$(MAKE) -C lambda all

plan: lambda
	cd infra && terraform plan

deploy: lambda
	cd infra && terraform apply
	$(MAKE) skill

skill:
	./skill/deploy.sh

root-ca: AmazonRootCA1.pem

AmazonRootCA1.pem:
	curl -fsSL -o $@ https://www.amazontrust.com/repository/AmazonRootCA1.pem

clean:
	$(MAKE) -C lambda clean
