#!/bin/bash
# ==============================================================================
# Nombre: setup_backend.sh
# Descripción: Crea el Bucket S3 y la Tabla DynamoDB para el Remote State.
# Mejores Prácticas: Versionado, Cifrado, Bloqueo de Acceso Público.
# ==============================================================================

set -e # Salir inmediatamente si un comando falla

# --- CONFIGURACIÓN ---
REGION="us-east-1"
PROJECT_NAME="aether-sre-lab"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="tfstate-${PROJECT_NAME}-${ACCOUNT_ID}"
TABLE_NAME="tflock-${PROJECT_NAME}"

echo "--- [BACKEND] Iniciando aprovisionamiento del Backend Remoto ---"

# 1. CREACIÓN DEL BUCKET S3
if ! aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
    echo "[+] Creando bucket S3: $BUCKET_NAME..."
    aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION"
    
    # Habilitar Versionado (SRE: Rollback de estado si algo falla)
    aws s3api put-bucket-versioning --bucket "$BUCKET_NAME" --versioning-configuration Status=Enabled
    
    # Aplicar Cifrado de lado del servidor (Seguridad)
    aws s3api put-bucket-encryption --bucket "$BUCKET_NAME" --server-side-encryption-configuration '{
        "Rules": [{"ApplyServerSideEncryptionByDefault": {"SSEAlgorithm": "AES256"}}]
    }'

    # Bloquear acceso público (Cumplimiento de Seguridad)
    aws s3api put-public-access-block --bucket "$BUCKET_NAME" --public-access-block-configuration '{
        "BlockPublicAcls": true, "IgnorePublicAcls": true, "BlockPublicPolicy": true, "RestrictPublicBuckets": true
    }'
else
    echo "[!] El bucket S3 ya existe. Operación omitida por idempotencia."
fi

# 2. CREACIÓN DE LA TABLA DYNAMODB (LOCKING)
if ! aws dynamodb describe-table --table-name "$TABLE_NAME" 2>/dev/null; then
    echo "[+] Creando tabla DynamoDB: $TABLE_NAME..."
    aws dynamodb create-table \
        --table-name "$TABLE_NAME" \
        --attribute-definitions AttributeName=LockID,AttributeType=S \
        --key-schema AttributeName=LockID,KeyType=HASH \
        --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
        --region "$REGION"
    
    echo "Esperando a que la tabla esté activa..."
    aws dynamodb wait table-exists --table-name "$TABLE_NAME"
else
    echo "[!] La tabla DynamoDB ya existe. Operación omitida."
fi

echo "--- [BACKEND] Configuración completada con éxito ---"
echo ">> Copia estos valores para tu main.tf:"
echo "BUCKET: $BUCKET_NAME"
echo "DYNAMODB_TABLE: $TABLE_NAME"
echo "REGION: $REGION"
