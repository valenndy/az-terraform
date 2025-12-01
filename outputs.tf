output "resource_group_name" {
  description = "Nombre del Resource Group creado"
  value       = azurerm_resource_group.rg.name
}

output "function_app_name" {
  description = "Nombre de la Function App"
  value       = azurerm_linux_function_app.function.name
}

output "function_default_hostname" {
  description = "Hostname por defecto de la Function App"
  value       = azurerm_linux_function_app.function.default_hostname
}

output "application_insights_key" {
  description = "Instrumentation key de Application Insights"
  value       = azurerm_application_insights.ai.instrumentation_key
  sensitive   = true
}
