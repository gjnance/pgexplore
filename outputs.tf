output "resource_group_id" {
  value = azurerm_resource_group.pgexplore.id
}
output "virtual_network_id" {
  value = azurerm_virtual_network.pgexplore.id
}
output "public_ip_address" {
  description = "VM Public IP Address:"
  value = azurerm_public_ip.pgexplore.ip_address
}
output "azurerm_mysql_flexible_server" {
  description = "MySQL - Flexible Server FQDN"
  value = azurerm_mysql_flexible_server.pgexplore.fqdn
}