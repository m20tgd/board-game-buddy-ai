data "archive_file" "kb_retrieve_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/index.py"
  output_path = "${path.module}/.terraform/build/kb_retrieve.zip"
}

resource "aws_lambda_function" "kb_retrieve" {
  function_name = "kb-retrieve"
  role          = aws_iam_role.kb_retrieve_lambda.arn
  runtime       = "python3.12"
  handler       = "index.handler"

  filename         = data.archive_file.kb_retrieve_zip.output_path
  source_code_hash = data.archive_file.kb_retrieve_zip.output_base64sha256
  timeout          = 30

  environment {
    variables = {
      KNOWLEDGE_BASE_ID     = aws_bedrockagent_knowledge_base.boardgame_rules.id
      GAMES_MANIFEST_BUCKET = aws_s3_bucket.boardgame_rules.bucket
      GAMES_MANIFEST_KEY    = "manifests/games.json"
    }
  }
}