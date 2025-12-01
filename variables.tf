variable "prefix" {
  description = "Prefijo usado para nombrar recursos (minúsculas, alfanumérico)."
  type        = string
  default     = "myfunc"
}

variable "location" {
  description = "Azure location donde desplegar los recursos."
  type        = string
  default     = "eastus"
}

variable "functions_runtime" {
  description = "Runtime para la Function App (node, dotnet, python, powershell)."
  type        = string
  default     = "node"
}
