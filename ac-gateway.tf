resource "aws_bedrockagentcore_gateway" "rules" {
  name            = "boardgame-rules-gateway-${random_id.bucket_suffix.hex}"
  role_arn        = aws_iam_role.agentcore_gateway.arn
  authorizer_type = "AWS_IAM"
  protocol_type   = "MCP"
}

resource "aws_bedrockagentcore_gateway_target" "rules_kb" {
  gateway_identifier = aws_bedrockagentcore_gateway.rules.gateway_id
  name               = "retrieve-rules"

  credential_provider_configuration {
    gateway_iam_role {}
  }

  target_configuration {
    mcp {
      lambda {
        lambda_arn = aws_lambda_function.kb_retrieve.arn

        tool_schema {
          inline_payload {
            name        = "retrieve_rules"
            description = "Retrieve board game rules passages from the Knowledge Base, optionally scoped by game."

            input_schema {
              type = "object"

              property {
                name        = "query"
                type        = "string"
                description = "Rules lookup or follow-up question."
                required    = true
              }

              property {
                name        = "game"
                type        = "string"
                description = "Optional game metadata filter (e.g. Terraforming Mars)."
              }

              property {
                name        = "top_k"
                type        = "integer"
                description = "Number of chunks to return (default 5)."
              }
            }
          }
        }
      }
    }
  }
}

resource "aws_bedrockagentcore_gateway_target" "kb_rules" {
  gateway_identifier = aws_bedrockagentcore_gateway.rules.gateway_id
  name               = "kb-rules-target"

  credential_provider_configuration {
    gateway_iam_role {}
  }

  target_configuration {
    mcp {
      lambda {
        lambda_arn = aws_lambda_function.kb_retrieve.arn

        tool_schema {
          inline_payload {
            name        = "list_games"
            description = "Return the catalog of available board game slugs, titles, and aliases from S3 before filtering kb_retrieve."

            input_schema {
              type        = "object"
              description = "No arguments required."
            }
          }

          inline_payload {
            name        = "kb_retrieve"
            description = "Retrieve grounded rulebook passages from the S3 Vector Knowledge Base using a canonical kebab-case game slug."

            input_schema {
              type        = "object"
              description = "Query parameters for rules retrieval."
            }
          }
        }
      }
    }
  }
}