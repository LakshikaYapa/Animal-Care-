output "vm_public_ip" {
  description = "Public IP address of the PawCare Azure VM"
  value       = azurerm_public_ip.pip.ip_address
}
