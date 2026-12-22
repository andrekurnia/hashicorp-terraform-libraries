locals {
  name = "${var.name_prefix}-${var.environment}-rg"

  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )
}

resource "azurerm_resource_group" "this" {
  name     = local.name
  location = var.location
  tags     = merge(local.tags, { Name = local.name })
}
