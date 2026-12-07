provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = terraform.workspace
      ManagedBy   = "Terraform"
    }
  }
}

provider "aws" {
  alias  = "global_events"
  region = "us-east-1"

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "account"
      ManagedBy   = "Terraform"
    }
  }
}