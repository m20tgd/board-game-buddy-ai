data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_iam_role" "bedrock_kb" {
  name = "boardgame-rules-bedrock-kb-role-${random_id.bucket_suffix.hex}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowBedrockAssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "bedrock_kb" {
  name = "boardgame-rules-bedrock-kb-policy"
  role = aws_iam_role.bedrock_kb.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "InvokeBedrockFoundationModels"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream"
        ]
        Resource = "arn:aws:bedrock:${data.aws_region.current.region}::foundation-model/*"
      },
      {
        Sid    = "ReadRulebookSourceBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.boardgame_rules.arn
      },
      {
        Sid    = "GetAndWriteRulebookAndMultimodalObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "${aws_s3_bucket.boardgame_rules.arn}/*"
      },
      {
        Sid    = "AccessS3VectorsBucketAndIndex"
        Effect = "Allow"
        Action = [
          "s3vectors:*"
        ]
        Resource = [
          aws_s3vectors_vector_bucket.boardgame_rules.vector_bucket_arn,
          aws_s3vectors_index.boardgame_rules.index_arn
        ]
      }
    ]
  })
}

output "bedrock_kb_role_arn" {
  value = aws_iam_role.bedrock_kb.arn
}