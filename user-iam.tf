resource "aws_iam_user" "netlify_rules_proxy" {
  name = "netlify-boardgame-rules-proxy"
  path = "/service-accounts/"
}

data "aws_iam_policy_document" "netlify_invoke_harness" {
  statement {
    sid    = "InvokeBoardgameRulesHarness"
    effect = "Allow"
    actions = [
      "bedrock-agentcore:InvokeAgentRuntime",
      "bedrock-agentcore:InvokeHarness",
    ]
    resources = [
      aws_bedrockagentcore_harness.boardgame_rules.arn,
    ]
  }
}

resource "aws_iam_user_policy" "netlify_invoke_harness" {
  name   = "invoke-boardgame-rules-harness"
  user   = aws_iam_user.netlify_rules_proxy.name
  policy = data.aws_iam_policy_document.netlify_invoke_harness.json
}

resource "aws_iam_access_key" "netlify_rules_proxy" {
  user = aws_iam_user.netlify_rules_proxy.name
}

output "netlify_harness_arn" {
  value = aws_bedrockagentcore_harness.boardgame_rules.arn
}

output "netlify_aws_access_key_id" {
  value = aws_iam_access_key.netlify_rules_proxy.id
}

output "netlify_aws_secret_access_key" {
  value     = aws_iam_access_key.netlify_rules_proxy.secret
  sensitive = true
}