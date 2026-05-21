resource "azurerm_nat_gateway" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_nat_gateway_public_ip_association" "this" {
  for_each = { for idx, id in var.public_ip_ids : tostring(idx) => id }

  nat_gateway_id       = azurerm_nat_gateway.this.id
  public_ip_address_id = each.value
}
