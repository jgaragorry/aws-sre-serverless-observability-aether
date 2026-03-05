#!/bin/bash
# ==============================================================================
# Propósito: Auditoría técnica y preparación de infraestructura local Aether.
# Mejoras: Validación de rutas de auto-provisioning y sanitización de entorno.
# ==============================================================================

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}--- [PRE-CHECK] Iniciando auditoría técnica del entorno ---${NC}"

# [MEJORA] Función de chequeo optimizada (Mantiene tu lógica original)
check_tool() {
    if ! command -v "$1" &> /dev/null; then
        echo -e "${RED}[ERROR]${NC} $1 no encontrado."
        return 1
    else
        echo -e "${GREEN}[OK]${NC} $1 detectado: $($1 --version | head -n 1)"
        return 0
    fi
}

# 1. Herramientas Base
check_tool "aws"
check_tool "terraform"
check_tool "python3"
check_tool "jq"

# 2. Validación de Docker (Tu lógica corregida para evitar el error de hoy)
if ! docker compose version &> /dev/null; then
    echo -e "${RED}[ERROR]${NC} Docker Compose V2 no detectado. Revisa permisos o instalación."
    exit 1
else
    echo -e "${GREEN}[OK]${NC} $(docker compose version)"
fi

# 3. [NUEVO] Validación de Infraestructura de Auto-Provisioning
# Esto asegura que Grafana NUNCA más se quede con la pantalla negra
echo -e "${YELLOW}[INFO]${NC} Validando carpetas de telemetría local..."
REQUIRED_PATHS=(
    "monitoring/grafana/provisioning/datasources"
    "monitoring/grafana/provisioning/dashboards"
    "monitoring/grafana/dashboards"
)

for path in "${REQUIRED_PATHS[@]}"; do
    if [ ! -d "$path" ]; then
        echo -e "${YELLOW}[FIX]${NC} Creando directorio faltante: $path"
        mkdir -p "$path"
    fi
done

# [NUEVO] Verificación de existencia de archivos críticos
if [ ! -f "monitoring/grafana/dashboards/lambda-stats.json" ]; then
    echo -e "${RED}[ALERTA]${NC} No se encuentra el JSON del dashboard. El auto-provisioning fallará."
else
    echo -e "${GREEN}[OK]${NC} Archivos de definición detectados."
fi

# 4. Validación de Identidad AWS (Tu lógica original)
if ! aws sts get-caller-identity --query "Arn" --output text &> /dev/null; then
    echo -e "${RED}[ERROR]${NC} Sesión de AWS expirada o inválida."
    exit 1
else
    echo -e "${GREEN}[OK]${NC} Identidad AWS validada."
fi

echo -e "${YELLOW}--- [PRE-CHECK] Todo listo. ¡A despegue mañana! ---${NC}"
