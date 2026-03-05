#!/bin/bash
# Aether SRE - Garbage Collector Exhaustivo (V2.0)
REGION="us-east-1"
PREFIX="aether-sre-lab"

echo "🧹 Iniciando purga TOTAL de escombros para el proyecto: $PREFIX"

# 1. Eliminar Log Groups (Escombros de ejecución)
echo "> [1/4] Buscando Log Groups huérfanos..."
LOG_GROUPS=$(aws logs describe-log-groups --region $REGION --query "logGroups[?contains(logGroupName, '$PREFIX')].logGroupName" --output text)
for log in $LOG_GROUPS; do
    echo "  🗑️ Eliminando Log Group: $log"
    aws logs delete-log-group --log-group-name "$log" --region $REGION
done

# 2. Eliminar Versiones y Capas de Lambda Huérfanas
echo "> [2/4] Buscando versiones de código persistentes..."
# Nota: Esto limpia si el nombre de la función aún existe o si hay capas con el prefijo
LAYERS=$(aws lambda list-layers --region $REGION --query "Layers[?contains(LayerName, '$PREFIX')].LayerArn" --output text)
for layer in $LAYERS; do
    VERSIONS=$(aws lambda list-layer-versions --layer-name "$layer" --region $REGION --query "LayerVersions[*].Version" --output text)
    for v in $VERSIONS; do
        echo "  🗑️ Eliminando Versión $v de la Capa: $layer"
        aws lambda delete-layer-version --layer-name "$layer" --version-number $v --region $REGION
    done
done

# 3. Fuerza la detención de cualquier ENI (Network Interface) zombi
echo "> [3/4] Buscando interfaces de red (ENIs) residuales..."
ENIS=$(aws ec2 describe-network-interfaces --region $REGION --filters "Name=description,Values=*$PREFIX*" --query "NetworkInterfaces[*].NetworkInterfaceId" --output text)
for eni in $ENIS; do
    echo "  🗑️ Desconectando y eliminando ENI: $eni"
    # Intentamos forzar el despegue si está pegada
    ATTACH_ID=$(aws ec2 describe-network-interfaces --network-interface-ids $eni --region $REGION --query "NetworkInterfaces[0].Attachment.AttachmentId" --output text)
    if [ "$ATTACH_ID" != "None" ]; then
        aws ec2 detach-network-interface --attachment-id $ATTACH_ID --region $REGION --force
        sleep 2
    fi
    aws ec2 delete-network-interface --network-interface-id $eni --region $REGION
done

# 4. Limpieza de Políticas IAM no adjuntas
echo "> [4/4] Buscando políticas IAM huérfanas con el prefijo..."
POLICIES=$(aws iam list-policies --scope Local --query "Policies[?contains(PolicyName, '$PREFIX')].Arn" --output text)
for policy in $POLICIES; do
    echo "  🗑️ Eliminando Política IAM: $policy"
    # Primero borramos todas las versiones de la política excepto la default
    VERSIONS=$(aws iam list-policy-versions --policy-arn $policy --query "Versions[?IsDefaultVersion==\`false\`].VersionId" --output text)
    for v in $VERSIONS; do
        aws iam delete-policy-version --policy-arn $policy --version-id $v
    done
    aws iam delete-policy --policy-arn $policy
done

echo "✨ Purga de escombros de Grado Militar completada. Tu nube está inmaculada."
