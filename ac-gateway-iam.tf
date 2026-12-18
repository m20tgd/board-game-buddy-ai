data "aws_iam_policy_document" "agentcore_gateway_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock-agentcore.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_iam_role" "agentcore_gateway" {
  name               = "boardgame-rules-gateway-role-${random_id.bucket_suffix.hex}"
  assume_role_policy = data.aws_iam_policy_document.agentcore_gateway_assume.json
}

data "aws_iam_policy_document" "agentcore_gateway_policy" {
  statement {
    sid       = "InvokeKbRetrieveLambda"
    effect    = "Allow"
    actions   = ["lambda:InvokeFunction"]
    resources = [aws_lambda_function.kb_retrieve.arn]
  }
}

resource "aws_iam_role_policy" "agentcore_gateway" {
  name   = "boardgame-rules-gateway-policy"
  role   = aws_iam_role.agentcore_gateway.id
  policy = data.aws_iam_policy_document.agentcore_gateway_policy.json
}
