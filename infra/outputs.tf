output "thing_arn" {
  value = aws_iot_thing.car_heater.arn
}

output "certificate_arn" {
  value = aws_iot_certificate.device.arn
}

output "lambda_arn" {
  value = aws_lambda_function.bridge.arn
}

output "cert_files" {
  description = "Files written for the home server."
  value = [
    local_sensitive_file.device_cert.filename,
    local_sensitive_file.device_key.filename,
  ]
}
