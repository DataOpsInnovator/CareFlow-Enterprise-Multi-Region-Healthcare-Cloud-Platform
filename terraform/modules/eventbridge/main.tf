resource "aws_cloudwatch_event_bus" "this" {
  name = var.name
  tags = var.tags
}

resource "aws_cloudwatch_event_rule" "clinical" {
  name           = "${var.name}-clinical-events"
  event_bus_name = aws_cloudwatch_event_bus.this.name
  event_pattern  = jsonencode({ source = ["careflow.clinical"] })
  tags           = var.tags
}

resource "aws_cloudwatch_event_target" "sqs" {
  rule           = aws_cloudwatch_event_rule.clinical.name
  event_bus_name = aws_cloudwatch_event_bus.this.name
  arn            = var.target_queue_arn
}

# S3 publishes EventBridge notifications to the account's default event bus.
resource "aws_cloudwatch_event_rule" "clinical_bucket" {
  name          = "${var.name}-s3-clinical-data"
  event_pattern = jsonencode({
    source         = ["aws.s3"]
    "detail-type" = ["Object Created", "Object Deleted"]
    detail         = {
      bucket = {
        name = [var.clinical_bucket_name]
      }
    }
  })
  tags = var.tags
}

resource "aws_cloudwatch_event_target" "clinical_bucket_sqs" {
  rule = aws_cloudwatch_event_rule.clinical_bucket.name
  arn  = var.target_queue_arn
}

resource "aws_sqs_queue_policy" "eventbridge_s3" {
  queue_url = var.target_queue_url
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "AllowEventBridgeS3Events"
      Effect    = "Allow"
      Principal = { Service = "events.amazonaws.com" }
      Action    = "sqs:SendMessage"
      Resource  = var.target_queue_arn
      Condition = {
        ArnEquals = {
          "aws:SourceArn" = aws_cloudwatch_event_rule.clinical_bucket.arn
        }
      }
    }]
  })
}
