#!/bin/bash

# Script de despliegue automatizado para Azure Function con Terraform
set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Función para logging
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

# Verificar que estamos en el directorio correcto
if [ ! -f "deploy.sh" ]; then
    log_error "Ejecuta este script desde el directorio raíz del proyecto"
    exit 1
fi

# Variables por defecto
PREFIX="${1:-myproj}"
LOCATION="${2:-eastus}"
AUTO_APPROVE="${3:-false}"

echo "========================================="
echo "Azure Function Deployment Script"
echo "========================================="
echo ""
echo "Configuración:"
echo "  PREFIX:   $PREFIX"
echo "  LOCATION: $LOCATION"
echo ""

# Verificar Terraform
log_info "Verificando instalación de Terraform..."
if ! command -v terraform >/dev/null 2>&1; then
    log_error "Terraform no está instalado"
    echo "Instalar desde: https://developer.hashicorp.com/terraform/downloads"
    exit 1
fi
terraform version | head -n1

# Verificar Azure CLI
log_info "Verificando instalación de Azure CLI..."
if ! command -v az >/dev/null 2>&1; then
    log_error "Azure CLI no está instalado"
    echo "Instalar desde: https://aka.ms/InstallAzureCLIDeb"
    exit 1
fi
az version --query '"azure-cli"' -o tsv 2>/dev/null || echo "Azure CLI detectado"

# Verificar autenticación Azure
log_info "Verificando autenticación Azure..."
if ! az account show >/dev/null 2>&1; then
    log_error "No estás autenticado en Azure"
    echo "Ejecuta: az login"
    exit 1
fi

log_info "Autenticado correctamente"
az account show --output table
echo ""

# Terraform Init
log_info "Inicializando Terraform..."
terraform init -input=false

# Terraform Format
log_info "Formateando archivos Terraform..."
terraform fmt

# Terraform Validate
log_info "Validando configuración..."
terraform validate

# Terraform Plan
log_info "Generando plan de ejecución..."
terraform plan \
    -var "prefix=${PREFIX}" \
    -var "location=${LOCATION}" \
    -out=tfplan \
    -input=false

# Terraform Apply
if [ "$AUTO_APPROVE" = "true" ]; then
    log_info "Aplicando infraestructura (auto-approve)..."
    terraform apply -auto-approve tfplan
else
    log_info "Aplicando infraestructura..."
    terraform apply tfplan
fi

# Mostrar outputs
echo ""
log_info "Despliegue completado exitosamente"
echo ""
echo "Outputs:"
terraform output

# Información adicional
echo ""
echo "========================================="
echo "Recursos desplegados correctamente"
echo "========================================="
echo ""
echo "Resource Group: ${PREFIX}-rg"
echo "Function App:   ${PREFIX}-func"
echo ""
echo "Para ver la Function App en el portal:"
echo "https://portal.azure.com"
echo ""
echo "Para destruir los recursos:"
echo "  terraform destroy -var \"prefix=${PREFIX}\" -var \"location=${LOCATION}\""
echo ""
