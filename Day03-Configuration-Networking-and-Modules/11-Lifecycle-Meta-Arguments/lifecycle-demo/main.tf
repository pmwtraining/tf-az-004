# Isolated local-only lifecycle demonstration.
# This directory contains no Azure provider, Azure resources, or Azure credentials.

resource "terraform_data" "revision" {
  triggers_replace = var.deployment_revision
}

resource "terraform_data" "application" {
  input = "training-application"

  lifecycle {
    replace_triggered_by = [
      terraform_data.revision
    ]
  }
}

resource "terraform_data" "replacement_example" {
  triggers_replace = var.replacement_revision

  lifecycle {
    create_before_destroy = true
  }
}
