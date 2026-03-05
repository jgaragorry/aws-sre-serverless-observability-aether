#!/bin/bash
# Aether SRE - Auditoría de Recursos Huérfanos
# Objetivo: Detectar escombros post-destroy

REGION="us-east-1"
PROJECT_TAG="aether"

echo -e "\n🔍 [AUDITORÍA] Iniciando barrido exhaustivo en $REGION..."
echo "-------------------------------------------------------"

# 1. Verificar Funciones Lambda
echo -n "[1/5] Revisando Lambdas... "
LAMBDAS=$(aws lambda list-functions --region $REGION --query "Functions[?contains(FunctionName, '$PROJECT_TAG')].FunctionName" --output text)
if [ -z "$LAMBDAS" ]; then echo "✅ Limpio"; else echo "⚠️  ZOMBI: $LAMBDAS"; fi

# 2. Verificar API Gateway (v2)
echo -n "[2/5] Revisando API Gateways... "
APIS=$(aws apigatewayv2 get-apis --region $REGION --query "Items[?contains(Name, '$PROJECT_TAG')].ApiId" --output text)
if [ -z "$APIS" ]; then echo "✅ Limpio"; else echo "⚠️  ZOMBI: $APIS"; fi

# 3. Verificar CloudWatch Log Groups (El escombro más común)
echo -n "[3/5] Revisando Grupos de Logs... "
LOGS=$(aws logs describe-log-groups --region $REGION --query "logGroups[?contains(logGroupName, '$PROJECT_TAG')].logGroupName" --output text)
if [ -z "$LOGS" ]; then echo "✅ Limpio"; else echo "⚠️  ESCOMBRO: $LOGS"; fi

# 4. Verificar Roles de IAM y Políticas
echo -n "[4/5] Revisando Roles IAM... "
ROLES=$(aws iam list-roles --query "Roles[?contains(RoleName, '$PROJECT_TAG')].RoleName" --output text)
if [ -z "$ROLES" ]; then echo "✅ Limpio"; else echo "⚠️  HUÉRFANO: $ROLES"; fi

# 5. Verificar Backend (S3 y DynamoDB)
echo -n "[5/5] Revisando Estado del Backend... "
S3=$(aws s3 ls | grep "$PROJECT_TAG-terraform-state")
DYNAMO=$(aws dynamodb list-tables --region $REGION --query "TableNames[?contains(@, '$PROJECT_TAG')]" --output text)
if [ -z "$S3" ] && [ -z "$DYNAMO" ]; then echo "✅ Limpio"; else echo "⚠️  ACTIVO: $S3 $DYNAMO"; fi

echo "-------------------------------------------------------"
echo "✅ Auditoría finalizada. Si todo está en 'Limpio', puedes dormir tranquilo."
