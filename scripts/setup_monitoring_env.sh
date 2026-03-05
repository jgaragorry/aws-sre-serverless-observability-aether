#!/bin/bash
# Propósito: Extraer credenciales de AWS CLI y crear el archivo .env para el monitoreo.
# Idempotencia: Sobrescribe el .env con las credenciales actuales del perfil.

set -e

ENV_FILE="monitoring/.env"

echo "--- [MONITORING] Extrayendo credenciales del AWS CLI ---"

# Extraer Access Key y Secret Key del perfil por defecto
ACCESS_KEY=$(aws configure get aws_access_key_id)
SECRET_KEY=$(aws configure get aws_secret_access_key)

if [ -z "$ACCESS_KEY" ] || [ -z "$SECRET_KEY" ]; then
    echo "Error: No se encontraron credenciales en el AWS CLI. Ejecuta 'aws configure'."
    exit 1
fi

# Crear el archivo .env (Este archivo está en el .gitignore que creamos, así que es seguro)
cat <<EOF > $ENV_FILE
AWS_ACCESS_KEY_ID=$ACCESS_KEY
AWS_SECRET_ACCESS_KEY=$SECRET_KEY
EOF

chmod 600 $ENV_FILE
echo "--- [MONITORING] Archivo .env generado exitosamente en monitoring/ ---"
