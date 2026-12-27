resource "aws_lambda_function" "example" {
  function_name = "example_lambda"
  role          = aws_iam_role.iam_for_lambda.arn #role attached to lambda
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.9"

  filename = "lambda_function.zip"

  source_code_hash = filebase64sha256("lambda_function.zip")
}



### Creation of roles ###
resource "aws_iam_role" "iam_for_lambda" {
  name = "iam_for_lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })
}


### creation of policy for lambda and attaching it to the role ###
resource "aws_iam_role_policy" "policy_for_lambda" {
  name = "policy_for_lambda"
  role = aws_iam_role.iam_for_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "events:InvokeFunction"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

###### Event bridge IAM role #######
resource "aws_iam_role" "scheduler_role" {
  name = "eventbridge-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "scheduler.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })
}

###### IAM policy for EventBridge scheduler role ###
resource "aws_iam_role_policy" "scheduler_policy" {
  name = "scheduler_policy"
  role = aws_iam_role.scheduler_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "lambda:InvokeFunction"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}




resource "aws_scheduler_schedule" "job" {
  name                = "run-lambda-job"
  schedule_expression = "cron(0 9 * * ? *)"
  flexible_time_window { mode = "OFF" }
  target { 
    arn = aws_lambda_function.example.arn
      role_arn = aws_iam_role.scheduler_role.arn 
      }
}



####### TRY S3 EVENT BRIDGE Rule to trigger Lambda
