data "aws_iam_policy_document" "bedrock_agentcore_harness_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["bedrock-agentcore.amazonaws.com"] #
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id] #
    }

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:bedrock-agentcore:eu-west-2:${data.aws_caller_identity.current.account_id}:*"] #
    }
  }
}

resource "aws_iam_role" "bedrock_agentcore_harness" {
  name               = "boardgame-rules-harness-role-${random_id.bucket_suffix.hex}"
  assume_role_policy = data.aws_iam_policy_document.bedrock_agentcore_harness_assume.json
}

data "aws_iam_policy_document" "bedrock_agentcore_harness_policy" {
  statement {
    sid    = "InvokeFoundationModelAndInferenceProfiles"
    effect = "Allow"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
      "bedrock:GetInferenceProfile"
    ]
    resources = [
      "arn:aws:bedrock:eu-west-2:${data.aws_caller_identity.current.account_id}:inference-profile/global.amazon.nova-2-lite-v1:0",
      "arn:aws:bedrock:*::foundation-model/amazon.nova*"
    ]
  }

  statement {
    sid    = "InvokeAgentCoreGateway"
    effect = "Allow"
    actions = [
      "bedrock-agentcore:InvokeGateway",
      "bedrock-agentcore:InvokeGatewayMcp"
    ]
    resources = [aws_bedrockagentcore_gateway.rules.gateway_arn]
  }
}

resource "aws_iam_role_policy" "bedrock_agentcore_harness" {
  name   = "boardgame-rules-harness-policy"
  role   = aws_iam_role.bedrock_agentcore_harness.id
  policy = data.aws_iam_policy_document.bedrock_agentcore_harness_policy.json
}