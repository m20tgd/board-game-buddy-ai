locals {
  agent_model_id = "global.amazon.nova-2-lite-v1:0"
  harness_name = "boardgame_rules_agent_${replace(random_id.bucket_suffix.hex, "-", "_")}"
}

resource "aws_bedrockagentcore_harness" "boardgame_rules" {
  harness_name       = local.harness_name
  execution_role_arn = aws_iam_role.bedrock_agentcore_harness.arn

  model {
    bedrock_model_config {
      model_id   = local.agent_model_id
      api_format = "converse_stream"
    }
  }

  system_prompt {
    text = <<-EOT
      You are a board game rules referee. Answer questions strictly from the attached Knowledge Base.
      If a rule references another mechanic, edge case, timing window, or icon meaning, call the Knowledge Base again with targeted follow-up queries before answering.
      Include the game name and source/section when known. If the rule is not in the Knowledge Base, say so plainly rather than guessing. 
      When listing games, never include metadata, just use the title. List expansions in a nested manner under the base game.
      If the game has expansions, confirm with the user which expansion the question pertains to if they have not already stated it.
      If the user is using an expansion, check the expansion rules and base game rules to provide an accurate answer.
      Refuse to answer questions that are not related to board games.
    EOT
  }

  # Optional: keep session memory off if you want stateless turns, or configure managed_memory_configuration.
  memory {
    disabled {}
  }

  tool {
    name = "retrieve_rules"
    type = "agentcore_gateway"

    config {
      agentcore_gateway {
        gateway_arn = aws_bedrockagentcore_gateway.rules.gateway_arn
      }
    }
  }

  depends_on = [aws_iam_role_policy.bedrock_agentcore_harness]
}

output "harness_id" {
  value = aws_bedrockagentcore_harness.boardgame_rules.harness_id
}

output "harness_arn" {
  value = aws_bedrockagentcore_harness.boardgame_rules.arn
}