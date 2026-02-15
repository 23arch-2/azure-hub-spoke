locals {
  tags = {
    environment = var.environment
    project     = "hub-spoke"
    managed_by  = "terraform"
  }
}
