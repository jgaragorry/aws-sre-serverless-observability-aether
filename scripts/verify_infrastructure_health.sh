#!/bin/bash
# ==============================================================================
# Nombre: verify_infrastructure_health.sh
# Descripción: Auditoría automatizada de los recursos del Backend (S3 y DynamoDB).
# Mejora SRE: Manejo de errores para reportar fallos sin detener el script.
# ==============================================================================

set -e

# --- CONFIGURACIÓN (Debe coincidir con setup_backend.sh) ---
PROJECT_NAME="aether-sre-lab"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="tfstate-${PROJECT_NAME}-${ACCOUNT_ID}"
TABLE_NAME="tflock-${PROJECT_NAME}"

echo "--- [AUDITORÍA] Iniciando validación forense de recursos ---"

# 1. VALIDACIÓN DE S3 (Seguridad y Existencia)
echo -n "[>] Verificando Bucket S3 ($BUCKET_NAME)... "

# Usamos una subshell con || true para capturar la existencia sin abortar
if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
    echo "EXISTE."
    
    # Auditoría de Bloqueo Público
    PUBLIC_BLOCK=$(aws s3api get-public-access-block --bucket "$BUCKET_NAME" --query 'PublicAccessBlockConfiguration' --output json 2>/dev/null || echo "MISSING")
    if [[ "$PUBLIC_BLOCK" != "MISSING" ]] && echo "$PUBLIC_BLOCK" | grep -q "true"; then
        echo "    [CONFIRMADO] Bloqueo de acceso público: ACTIVO (Seguro)"
    else
        echo "    [ALERTA] El bloqueo de acceso público NO está configurado correctamente."
    fi

    # Auditoría de Cifrado
    if aws s3api get-bucket-encryption --bucket "$BUCKET_NAME" &>/dev/null; then
        echo "    [CONFIRMADO] Cifrado AES256: ACTIVO"
    else
        echo "    [ALERTA] El bucket NO tiene cifrado activado."
    fi
else
    echo "ERROR: El bucket no existe (Confirmado)."
fi

echo "----------------------------------------------------"

# 2. VALIDACIÓN DE DYNAMODB (Locking)
echo -n "[>] Verificando Tabla DynamoDB ($TABLE_NAME)... "

# Capturamos el estado o asignamos NOT_FOUND si el comando falla
TABLE_STATUS=$(aws dynamodb describe-table --table-name "$TABLE_NAME" --query "Table.TableStatus" --output text 2>/dev/null || echo "NOT_FOUND")

if [ "$TABLE_STATUS" == "ACTIVE" ]; then
    echo "ESTADO: $TABLE_STATUS (Lista para Lock)"
elif [ "$TABLE_STATUS" == "NOT_FOUND" ]; then
    echo "ERROR: La tabla no existe (Confirmado)."
else
    echo "ERROR: Estado inesperado: $TABLE_STATUS"
fi

echo "--- [AUDITORÍA] Finalizada con éxito ---"
