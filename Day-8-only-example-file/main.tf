# creation of lambda function 
resource "aws_lambda_function" "example" {
  function_name = "dev-function-1"
  role = aws_iam_role.lambda-role.arn  # IAM role attached to lambda 
# handler       = "index.handler"
  handler = "lambda_function.lambda_handler"
  runtime       = "python3.9"

  filename = "lambda_function.zip"


}

# creation of iam role 
resource "aws_iam_role" "lambda-role" {
    name = "lambda-role"

    assume_role_policy = jsonencode  ({

    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Service": "lambda.amazonaws.com"
            }
        },
    ]
})
  
}

# creation a IAM role policies
resource "aws_iam_role_policy" "lambda-role" {
  name = "lambda-role-policy"
  role = aws_iam_role.lambda-role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sts:AssumeRole",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
         Resource = "*"
      }
    ]
  })
}


