variable "yourname" {}
variable "location" {}

output "nameconv" {
  value = join("-",[
    "pmwitf",
    var.yourname,
    var.location])
}