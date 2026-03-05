#!/bin/bash
# ==============================================================================
# Nombre: cleanup_backend.sh
# Descripción: Eliminación TOTAL del Backend (S3 y DynamoDB).
# Seguridad: Requiere doble confirmación y limpia versiones de S3.
# ==============================================================================

set -e

# --- CONFIGURACIÓN ---
PROJECT_NAME="aether-sre-lab"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="tfstate-aether-sre-lab-${ACCOUNT_ID}"
TABLE_NAME="tflock-aether-sre-lab"

echo "############################################################"
echo "⚠️  ADVERTENCIA DE SEGURIDAD ⚠️"
echo "Estás a punto de eliminar el BACKEND de Terraform."
echo "Si existen recursos desplegados por Terraform, perderás el"
echo "rastreo de los mismos y quedarán como ESCOMBROS TECNOLÓGICOS."
echo "############################################################"
echo ""
read -p "¿Estás ABSOLUTAMENTE seguro de borrar el bucket $BUCKET_NAME y la tabla $TABLE_NAME? (s/n): " confirm

if [[ $confirm != "s" ]]; then
    echo "Operación cancelada por el usuario."
    exit 0
fi

echo "--- [CLEANUP] Iniciando proceso de eliminación... No cierres la terminal ---"

# 1. ELIMINAR VERSIONES DE S3 (Obligatorio para buckets con versionado)
if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
    echo "[>] Vaciando todas las versiones del bucket $BUCKET_NAME..."
    
    # Obtener y eliminar todas las versiones
    versions=$(aws s3api list-object-versions --bucket "$BUCKET_NAME" --output json --query '{Objects: Versions[].{Key:Key,VersionId:VersionId}}')
    if [ "$(echo $versions | jq '.Objects')" != "null" ]; then
        aws s3api delete-objects --bucket "$BUCKET_NAME" --delete "$versions" > /dev/null
    fi

    # Obtener y eliminar marcadores de eliminación (Delete Markers)
    markers=$(aws s3api list-object-versions --bucket "$BUCKET_NAME" --output json --query '{Objects: DeleteMarkers[].{Key:Key,VersionId:VersionId}}')
    if [ "$(echo $markers | jq '.Objects')" != "null" ]; then
        aws s3api delete-objects --bucket "$BUCKET_NAME" --delete "$markers" > /dev/null
    fi

    # Eliminar el bucket propiamente dicho
    echo "[>] Eliminando bucket S3..."
    aws s3api delete-bucket --bucket "$BUCKET_NAME"
    echo "[OK] Bucket S3 eliminado."
else
    echo "[!] El bucket S3 no existe. Saltando..."
fi

# 2. ELIMINAR TABLA DYNAMODB
if aws dynamodb describe-table --table-name "$TABLE_NAME" 2>/dev/null; then
    echo "[>] Eliminando tabla DynamoDB $TABLE_NAME..."
    aws dynamodb delete-table --table-name "$TABLE_NAME" > /dev/null
    
    echo "Esperando confirmación de eliminación de la tabla..."
    aws dynamodb wait table-not-exists --table-name "$TABLE_NAME"
    echo "[OK] Tabla DynamoDB eliminada."
else
    echo "[!] La tabla DynamoDB no existe. Saltando..."
fi

echo "--- [CLEANUP] Proceso finalizado. El entorno está limpio. ---"
