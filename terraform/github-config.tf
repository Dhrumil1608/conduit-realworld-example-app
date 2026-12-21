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

variable "github_oidc_subject_prefix" {
  description = "Exact GitHub OIDC repository subject prefix"
  type        = string

  validation {
    condition = can(regex(
      "^repo:([A-Za-z0-9_.-]+@[0-9]+/[A-Za-z0-9_.-]+@[0-9]+|[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)$",
      var.github_oidc_subject_prefix
    ))
    error_message = "Provide an exact GitHub repository OIDC subject prefix without wildcards or environment suffix."
  }
}