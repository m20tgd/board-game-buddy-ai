resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "boardgame_rules" {
  bucket = "boardgame-rules-kb-${random_id.bucket_suffix.hex}"
}

resource "aws_s3vectors_vector_bucket" "boardgame_rules" {
  vector_bucket_name = "boardgame-rules-vectors-${random_id.bucket_suffix.hex}"
}

resource "aws_s3vectors_index" "boardgame_rules" {
  index_name         = "rulebook-multimodal-index"
  vector_bucket_name = aws_s3vectors_vector_bucket.boardgame_rules.vector_bucket_name
  data_type          = "float32"
  dimension          = 1024
  distance_metric    = "cosine"
}

output "rulebook_bucket_name" {
  value = aws_s3_bucket.boardgame_rules.bucket
}

output "vector_bucket_arn" {
  value = aws_s3vectors_vector_bucket.boardgame_rules.vector_bucket_arn
}

output "vector_index_arn" {
  value = aws_s3vectors_index.boardgame_rules.index_arn
}
