#!/bin/bash
set -e

echo "=== Script de prueba de Terraform para Azure Function ==="
echo

# Cambiar al directorio terraform
cd "$(dirname "$0")"

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${YELLOW}1. Verificando instalación de Terraform...${NC}"
if command -v terraform >/dev/null 2>&1; then
    echo -e "${GREEN}✓ Terraform instalado:${NC}"
    terraform version | head -n1
else
    echo -e "${RED}✗ Terraform no encontrado. Instálalo desde: https://developer.hashicorp.com/terraform/downloads${NC}"
    exit 1
fi

echo
echo -e "${YELLOW}2. Verificando instalación de Azure CLI...${NC}"
if command -v az >/dev/null 2>&1; then
    echo -e "${GREEN}✓ Azure CLI instalado:${NC}"
    az version --output json 2>/dev/null | grep -o '"azure-cli": "[^"]*"' || echo "Azure CLI $(az version --query '"azure-cli"' -o tsv 2>/dev/null)"
else
    echo -e "${YELLOW}⚠ Azure CLI no encontrado. Instálalo desde: https://aka.ms/InstallAzureCLIDeb${NC}"
    echo "  Nota: Necesitarás Azure CLI para 'terraform apply'"
fi

echo
echo -e "${YELLOW}3. Verificando autenticación de Azure...${NC}"
if command -v az >/dev/null 2>&1; then
    if az account show >/dev/null 2>&1; then
        echo -e "${GREEN}✓ Azure CLI autenticado:${NC}"
        az account show --output table
    else
        echo -e "${YELLOW}⚠ Azure CLI no autenticado. Ejecuta 'az login' antes de aplicar.${NC}"
    fi
else
    echo -e "${YELLOW}⚠ Saltando verificación (Azure CLI no instalado)${NC}"
fi

echo
echo -e "${YELLOW}4. Formateando archivos Terraform...${NC}"
terraform fmt
echo -e "${GREEN}✓ Archivos formateados${NC}"

echo
echo -e "${YELLOW}5. Validando configuración Terraform...${NC}"
terraform validate
echo -e "${GREEN}✓ Configuración válida${NC}"

echo
echo -e "${YELLOW}6. Ejecutando terraform plan (modo dry-run)...${NC}"
echo "Variables: prefix=test, location=eastus"
echo

# Intentar plan - si falla por credenciales, mostrar mensaje
if terraform plan -var "prefix=test" -var "location=eastus" -out=tfplan -input=false 2>&1; then
    echo
    echo -e "${GREEN}✓ Plan generado exitosamente${NC}"
    echo
    echo "Para aplicar los cambios, ejecuta:"
    echo "  terraform apply tfplan"
    echo
    echo "Para ver el plan detallado:"
    echo "  terraform show tfplan"
else
    EXIT_CODE=$?
    echo
    if [ $EXIT_CODE -ne 0 ]; then
        echo -e "${RED}✗ El plan falló.${NC}"
        echo
        echo "Posibles causas:"
        echo "  1. No estás autenticado: ejecuta 'az login'"
        echo "  2. No tienes permisos en la suscripción"
        echo "  3. Error en la configuración de Terraform"
        echo
        echo "Para autenticarte con Azure:"
        echo "  az login"
        echo "  az account set --subscription <SUBSCRIPTION_ID>"
    fi
fi

echo
echo -e "${YELLOW}=== Resumen ===${NC}"
echo "Archivos Terraform listos en: $(pwd)"
echo "Próximos pasos:"
echo "  1. Autentícate: az login"
echo "  2. Revisa el plan: terraform plan -var 'prefix=myproj' -var 'location=eastus'"
echo "  3. Aplica: terraform apply -var 'prefix=myproj' -var 'location=eastus'"
echo "  4. Destruye (cuando termines): terraform destroy"
