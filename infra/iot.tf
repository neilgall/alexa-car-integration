# IoT Thing that represents the car heater. The existing Thing is imported:
#   terraform import aws_iot_thing.car_heater car_heater

resource "aws_iot_thing" "car_heater" {
  name = var.thing_name
}

# Device certificate. Terraform generates the key pair, so the private key
# ends up in terraform.tfstate. Keep that file private.
resource "aws_iot_certificate" "device" {
  active = true
}

# Only what car_iot/shadow.py needs: connect as the car_iot client, and
# read/write this Thing's classic shadow.
resource "aws_iot_policy" "device" {
  name = var.device_policy_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["iot:Connect"]
        Resource = "arn:aws:iot:${var.region}:${data.aws_caller_identity.current.account_id}:client/${var.mqtt_client_id}"
      },
      {
        Effect = "Allow"
        Action = ["iot:Publish", "iot:Receive"]
        Resource = [
          "arn:aws:iot:${var.region}:${data.aws_caller_identity.current.account_id}:topic/$aws/things/${var.thing_name}/shadow/*"
        ]
      },
      {
        Effect = "Allow"
        Action = ["iot:Subscribe"]
        Resource = [
          "arn:aws:iot:${var.region}:${data.aws_caller_identity.current.account_id}:topicfilter/$aws/things/${var.thing_name}/shadow/*"
        ]
      }
    ]
  })
}

data "aws_caller_identity" "current" {}

resource "aws_iot_policy_attachment" "device" {
  policy = aws_iot_policy.device.name
  target = aws_iot_certificate.device.arn
}

resource "aws_iot_thing_principal_attachment" "device" {
  thing     = aws_iot_thing.car_heater.name
  principal = aws_iot_certificate.device.arn
}

# Written next to the repo root so the Dockerfile's COPY picks them up.
resource "local_sensitive_file" "device_cert" {
  content              = aws_iot_certificate.device.certificate_pem
  filename             = "${var.cert_output_dir}/thing.crt"
  file_permission      = "0600"
  directory_permission = "0700"
}

resource "local_sensitive_file" "device_key" {
  content              = aws_iot_certificate.device.private_key
  filename             = "${var.cert_output_dir}/thing-private.pem.key"
  file_permission      = "0600"
  directory_permission = "0700"
}
