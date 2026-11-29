# Alexa-facing Lambda. The existing function is imported:
#   terraform import aws_lambda_function.bridge alexa-renault-car-bridge
#   terraform import aws_iam_role.lambda alexa-renault-car-bridge-role

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda" {
  name               = var.lambda_role_name
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# The handler calls iot-data update_thing_shadow on car_heater, and nothing else.
resource "aws_iam_role_policy" "lambda_iot" {
  name = "update-car-heater-shadow"
  role = aws_iam_role.lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["iot:UpdateThingShadow", "iot:GetThingShadow"]
        Resource = aws_iot_thing.car_heater.arn
      }
    ]
  })
}

resource "aws_lambda_function" "bridge" {
  function_name    = var.lambda_function_name
  role             = aws_iam_role.lambda.arn
  runtime          = var.lambda_runtime
  handler          = var.lambda_handler
  filename         = var.lambda_zip_path
  source_code_hash = filebase64sha256(var.lambda_zip_path)
  timeout          = var.lambda_timeout
  memory_size      = var.lambda_memory_size
}

# Lets the Alexa skill invoke this function. Created only once the skill ID is known.
resource "aws_lambda_permission" "alexa_skill" {
  count = var.alexa_skill_id == "" ? 0 : 1

  statement_id       = "AllowAlexaSkillInvoke"
  action             = "lambda:InvokeFunction"
  function_name      = aws_lambda_function.bridge.function_name
  principal          = "alexa-appkit.amazon.com"
  event_source_token = var.alexa_skill_id
}
