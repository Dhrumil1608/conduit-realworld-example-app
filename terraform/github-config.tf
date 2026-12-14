
# ---------------------------------------------------------
# DATA SOURCES AND PIPELINE VARIABLES
# ---------------------------------------------------------

data "aws_partition" "current" {}

variable "github_repository" {
  description = "GitHub repository in owner/repository format"
  type        = string
}

variable "github_branch" {
  description = "Git branch used for automatic deployments"
  type        = string
}
