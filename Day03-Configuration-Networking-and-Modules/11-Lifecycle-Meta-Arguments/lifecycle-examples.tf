# These built-in terraform_data resources demonstrate lifecycle behavior
# without creating Azure infrastructure.
#
# The root module remains a plan-only Azure exercise. Any apply-based
# demonstration must use a separate disposable copy with local state.
#
# Demonstration 1: replace_triggered_by
# Change deployment_revision. The revision resource is replaced because
# triggers_replace changes. The application resource is then replaced
# because its lifecycle rule refers to the revision resource.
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

# Demonstration 2: create_before_destroy
# Change replacement_revision. Terraform plans to create the replacement
# object before destroying the previous object.
resource "terraform_data" "replacement_example" {
  triggers_replace = var.replacement_revision

  lifecycle {
    create_before_destroy = true
  }
}
