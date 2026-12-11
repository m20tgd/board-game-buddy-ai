data "aws_bedrock_foundation_model" "embedding" {
  model_id = "amazon.titan-embed-text-v2:0"
}

resource "aws_bedrockagent_knowledge_base" "boardgame_rules" {
  name     = "boardgame-rules-kb-${random_id.bucket_suffix.hex}"
  role_arn = aws_iam_role.bedrock_kb.arn

  knowledge_base_configuration {
    type = "VECTOR"

    vector_knowledge_base_configuration {
      embedding_model_arn = data.aws_bedrock_foundation_model.embedding.model_arn

      embedding_model_configuration {
        bedrock_embedding_model_configuration {
          dimensions          = 1024
          embedding_data_type = "FLOAT32"
        }
      }
    }
  }

  storage_configuration {
    type = "S3_VECTORS"

    s3_vectors_configuration {
      index_arn = aws_s3vectors_index.boardgame_rules.index_arn
    }
  }

  depends_on = [
    aws_iam_role_policy.bedrock_kb
  ]
}

resource "aws_bedrockagent_data_source" "boardgame_rules" {
  name                 = "boardgame-rules-s3-source"
  knowledge_base_id    = aws_bedrockagent_knowledge_base.boardgame_rules.id
  data_deletion_policy = "RETAIN"

  data_source_configuration {
    type = "S3"

    s3_configuration {
      bucket_arn = aws_s3_bucket.boardgame_rules.arn
    }
  }

  vector_ingestion_configuration {
    chunking_configuration {
      chunking_strategy = "FIXED_SIZE"

      fixed_size_chunking_configuration {
        max_tokens         = 300
        overlap_percentage = 15
      }
    }
  }
}

output "data_source_id" {
  value = aws_bedrockagent_data_source.boardgame_rules.data_source_id
}

output "knowledge_base_id" {
  value = aws_bedrockagent_knowledge_base.boardgame_rules.id
}

output "knowledge_base_arn" {
  value = aws_bedrockagent_knowledge_base.boardgame_rules.arn
}

output "embedding_model_arn" {
  value = data.aws_bedrock_foundation_model.embedding.model_arn
}