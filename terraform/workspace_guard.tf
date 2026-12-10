resource "terraform_data" "workspace_guard" {
  input = terraform.workspace

  lifecycle {
    precondition {
      condition     = terraform.workspace != "default"
      error_message = "The default workspace is blocked. Run: terraform workspace select dev"
    }

    precondition {
      condition     = contains(["dev", "prod"], terraform.workspace)
      error_message = "Only the dev and prod workspaces are allowed."
    }

    precondition {
      condition     = var.environment == terraform.workspace
      error_message = "environment in the tfvars file does not match the selected workspace."
    }

    precondition {
      condition     = var.create_account_resources == (terraform.workspace == "dev")
      error_message = "Shared account-level resources must be managed by the dev workspace only."
    }

    precondition {
      condition = lookup(
        var.app_parameters,
        "ENVIRONMENT",
        ""
      ) == terraform.workspace

      error_message = "Application parameter ENVIRONMENT must match the selected workspace."
    }
  }
}