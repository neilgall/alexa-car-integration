variable "region" {
  description = "AWS region for the IoT Thing and the Lambda."
  type        = string
  default     = "eu-west-1"
}

variable "thing_name" {
  description = "IoT Thing name. Must match the shadow name used by car_iot/shadow.py."
  type        = string
  default     = "car_heater"
}

variable "mqtt_client_id" {
  description = "MQTT client ID used by car_iot/shadow.py."
  type        = string
  default     = "car_iot"
}

variable "device_policy_name" {
  description = "Name of the IoT policy granted to the device certificate."
  type        = string
  default     = "car_heater-device"
}

variable "cert_output_dir" {
  description = "Directory where thing.crt and thing-private.pem.key are written. Defaults to the repo root, where the Dockerfile expects them. Both files are git-ignored."
  type        = string
  default     = ".."
}

variable "lambda_function_name" {
  description = "Name of the Alexa-facing Lambda function."
  type        = string
  default     = "alexa-renault-car-bridge"
}

variable "lambda_role_name" {
  description = "Name of the IAM role used by the Lambda function."
  type        = string
  default     = "alexa-renault-car-bridge-role"
}

variable "lambda_zip_path" {
  description = "Path to the built Lambda deployment zip (produced by lambda/Makefile)."
  type        = string
  default     = "../lambda/build/lambda_function.zip"
}

variable "lambda_runtime" {
  description = "Lambda runtime. Confirm against the live function before first apply."
  type        = string
  default     = "python3.12"
}

variable "lambda_handler" {
  description = "Lambda handler entry point."
  type        = string
  default     = "lambda_function.lambda_handler"
}

variable "lambda_timeout" {
  description = "Lambda timeout in seconds. Alexa requires a response within 8 seconds."
  type        = number
  default     = 8
}

variable "lambda_memory_size" {
  description = "Lambda memory in MB."
  type        = number
  default     = 128
}

variable "alexa_skill_id" {
  description = "Alexa skill ID allowed to invoke the Lambda. Leave empty to skip the permission."
  type        = string
  default     = ""
}
