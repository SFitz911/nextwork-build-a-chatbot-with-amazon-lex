terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.70" }
  }
}
provider "aws" {
  region = var.region
}
variable "region" {
  type    = string
  default = "us-east-1"
}

# Real Amazon Lex V2 resources for BankerBot (validated with `terraform validate`; not applied: needs an AWS account)
resource "aws_iam_role" "lex" {
  name = "BankerBotLexRole"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "lexv2.amazonaws.com" } }]
  })
}

resource "aws_lexv2models_bot" "banker" {
  name                        = "BankerBot"
  description                 = "NextWork learning project - banking assistant"
  role_arn                    = aws_iam_role.lex.arn
  idle_session_ttl_in_seconds = 300
  data_privacy {
    child_directed = false
  }
}

resource "aws_lexv2models_bot_locale" "en" {
  bot_id                           = aws_lexv2models_bot.banker.id
  bot_version                      = "DRAFT"
  locale_id                        = "en_US"
  n_lu_intent_confidence_threshold = 0.40
}

resource "aws_lexv2models_intent" "welcome" {
  bot_id      = aws_lexv2models_bot.banker.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en.locale_id
  name        = "WelcomeIntent"
  dynamic "sample_utterance" {
    for_each = ["Hi", "Hello", "I need help", "Can you help me?", "Good morning"]
    content { utterance = sample_utterance.value }
  }
  closing_setting {
    active = true
    closing_response {
      message_group {
        message {
          plain_text_message { value = "Hi! I'm BB, the Banking Bot. How can I help you today?" }
        }
      }
    }
  }
}
