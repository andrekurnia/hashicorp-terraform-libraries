locals {
  name = "${var.name_prefix}-${var.environment}-vnet"

  tags = merge(
    {
      project     = var.project
      environment = var.environment
      managed_by  = "terraform"
    },
    var.tags,
  )

  nsg_rules = merge([
    for subnet_key, subnet in var.subnets : {
      for rule_key, rule in subnet.nsg_rules : "${subnet_key}/${rule_key}" => merge(rule, {
        subnet_key = subnet_key
        rule_key   = rule_key
      })
    }
  ]...)
}

resource "azurerm_virtual_network" "this" {
  name                = local.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  tags                = merge(local.tags, { Name = local.name })
}

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = "${var.name_prefix}-${var.environment}-${each.key}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = each.value.address_prefixes
  service_endpoints    = each.value.service_endpoints
}

resource "azurerm_network_security_group" "this" {
  for_each = var.subnets

  name                = "${var.name_prefix}-${var.environment}-${each.key}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = merge(local.tags, { Name = "${var.name_prefix}-${var.environment}-${each.key}-nsg" })
}

# Rules are separate resources because azurerm 4.x no longer accepts inline
# security_rule blocks on azurerm_network_security_group.
resource "azurerm_network_security_rule" "this" {
  for_each = local.nsg_rules

  name                        = each.value.rule_key
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.this[each.value.subnet_key].name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnets

  subnet_id                 = azurerm_subnet.this[each.key].id
  network_security_group_id = azurerm_network_security_group.this[each.key].id
}
