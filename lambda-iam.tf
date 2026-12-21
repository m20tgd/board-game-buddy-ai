data "aws_iam_policy_document" "kb_retrieve_lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "kb_retrieve_lambda" {
  name               = "boardgame-rules-kb-retrieve-role-${random_id.bucket_suffix.hex}"
  assume_role_policy = data.aws_iam_policy_document.kb_retrieve_lambda_assume.json
}

data "aws_iam_policy_document" "kb_retrieve_lambda_policy" {
  statement {
    sid       = "RetrieveFromRulesKb"
    effect    = "Allow"
    actions   = ["bedrock:Retrieve"]
    resources = [aws_bedrockagent_knowledge_base.boardgame_rules.arn]
  }
}

resource "aws_iam_role_policy" "kb_retrieve_lambda" {
  name   = "boardgame-rules-kb-retrieve-policy"
  role   = aws_iam_role.kb_retrieve_lambda.id
  policy = data.aws_iam_policy_document.kb_retrieve_lambda_policy.json
}

data "aws_iam_policy_document" "kb_retrieve_manifest" {
  statement {
    sid     = "ReadGamesManifest"
    effect  = "Allow"
    actions = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.boardgame_rules.arn}/manifests/games.json"]
  }
}

resource "aws_iam_role_policy" "kb_retrieve_manifest" {
  name   = "kb-retrieve-games-manifest"
  role   = aws_iam_role.kb_retrieve_lambda.id
  policy = data.aws_iam_policy_document.kb_retrieve_manifest.json
}

resource "aws_iam_role_policy_attachment" "kb_retrieve_lambda_logs" {
  role       = aws_iam_role.kb_retrieve_lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}