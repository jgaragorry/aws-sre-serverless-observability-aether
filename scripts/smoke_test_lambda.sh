#!/bin/bash
# Propósito: Invocar la Lambda y presentar resultados legibles.
# Mejora SRE: Formateo JSON y extracción de campos clave.

FUNCTION_NAME="aether-sre-lab-dev-api"

echo "--- [SMOKE TEST] Invocando Lambda: $FUNCTION_NAME ---"

# Invocación silenciosa guardando metadatos en una variable y el body en un archivo
RESPONSE_META=$(aws lambda invoke \
    --function-name "$FUNCTION_NAME" \
    --payload '{}' \
    --cli-binary-format raw-in-base64-out \
    --log-type Tail \
    response.json)

# 1. Extraer el StatusCode de la respuesta de AWS
AWS_STATUS=$(echo $RESPONSE_META | jq -r '.StatusCode')

echo "[+] AWS Lambda Status: $AWS_STATUS"

# 2. Formatear y mostrar el Body de la respuesta (la lógica de Python)
echo "[+] Respuesta del Servicio (Lógica Interna):"
if command -v jq &> /dev/null; then
    # Usamos jq dos veces: una para el objeto exterior y otra para el campo 'body' que es un string JSON
    cat response.json | jq -r '.body' | jq .
else
    cat response.json
fi

# 3. Limpieza
rm response.json
echo "--- [SMOKE TEST] Finalizado ---"
