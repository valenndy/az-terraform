# Infraestructura base para Azure Function (Terraform)

Configuración para desplegar una Azure Function App usando Terraform.

## Estructura del proyecto

```
az-terraform/
├── provider.tf              # Configuración del provider azurerm
├── main.tf                  # Recursos principales
├── variables.tf             # Variables de entrada
├── outputs.tf               # Outputs del módulo
├── terraform.tfvars.example # Plantilla de variables
├── deploy.sh                # Script de despliegue
├── test.sh                  # Script de validación
└── README.md                # Este archivo
```

Requisitos:
- Tener instalada la [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli).
- Tener instalada la [CLI de Terraform](https://developer.hashicorp.com/terraform/downloads) (>= 1.5.0).
- Haber hecho `az login` con la cuenta adecuada.

## Autenticación con Azure

### Opción 1: Azure CLI (desarrollo local)
```bash
az login
az account show
```

### Opción 2: Service Principal (CI/CD)
```bash
# Crear Service Principal
az ad sp create-for-rbac --name "terraform-sp" --role="Contributor" --scopes="/subscriptions/{SUBSCRIPTION_ID}"

# Exportar variables de entorno
export ARM_CLIENT_ID="<appId>"
export ARM_CLIENT_SECRET="<password>"
export ARM_SUBSCRIPTION_ID="<subscription_id>"
export ARM_TENANT_ID="<tenant>"
```

## Uso

1. Copiar archivo de variables (opcional):
```bash
cp terraform.tfvars.example terraform.tfvars
# Editar terraform.tfvars con tus valores
```

2. Inicializar Terraform:

```bash
terraform init
```

3. Formatear y validar:

```bash
terraform fmt
terraform validate
```

4. Ver plan de cambios:

```bash
terraform plan -var "prefix=myproj" -var "location=eastus"
```

5. Aplicar (desplegar):

```bash
terraform apply -var "prefix=myproj" -var "location=eastus"
```

O usar el script automatizado:

```bash
./deploy.sh myproj eastus
```

6. Destruir recursos:

```bash
terraform destroy
```

## Variables

- `prefix`: prefijo para nombres de recursos (por defecto `myfunc`). Máximo 10 caracteres, minúsculas alfanumérico.
- `location`: región de Azure (por defecto `eastus`).
- `functions_runtime`: runtime para la Function (por defecto `node`). Valores: `node`, `dotnet`, `python`, `powershell`.

## Recursos creados

- **Resource Group**: contenedor lógico para todos los recursos.
- **Storage Account**: almacenamiento requerido por Azure Functions.
- **Service Plan**: plan de hosting (Consumption/Y1) para la Function App.
- **Application Insights**: monitoreo y telemetría.
- **Linux Function App**: la Function App v4 con runtime Node.js 18.

## Notas

- El ejemplo usa recursos modernos: `azurerm_service_plan` y `azurerm_linux_function_app`.
- El plan es tipo **Consumption** (Y1) optimizado para costos.
- Para desplegar código en la Function App puedes usar:
  - `func azure functionapp publish <app-name>` (Azure Functions Core Tools)
  - `az functionapp deployment source config-zip`
  - Pipelines CI/CD (GitHub Actions, Azure DevOps)
- Application Insights captura logs y métricas automáticamente.

## Ejemplo de despliegue de función

Después de aplicar la infraestructura:

```bash
# Instalar Azure Functions Core Tools
npm install -g azure-functions-core-tools@4

# Crear proyecto de ejemplo
func init my-function --worker-runtime node
cd my-function
func new --template "HTTP trigger" --name HttpTrigger

# Desplegar
func azure functionapp publish <nombre-de-tu-function-app>
```
