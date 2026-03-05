#!/bin/bash
# Propósito: Crear la jerarquía de directorios estándar SRE/DevOps.
# Idempotencia: Si las carpetas existen, no hace nada.

PROJECT_ROOT="aws-sre-aether-lab"

echo "--- [ESTRUCTURA] Creando directorios para $PROJECT_ROOT ---"

mkdir -p $PROJECT_ROOT/{scripts,terraform,lambda,monitoring,docs}
mkdir -p $PROJECT_ROOT/terraform/{modules,environments/dev}
mkdir -p $PROJECT_ROOT/monitoring/{grafana,prometheus}
mkdir -p $PROJECT_ROOT/lambda/src

# Crear archivos vacíos iniciales para evitar errores de referencia
touch $PROJECT_ROOT/scripts/{precheck.sh,setup_backend.sh,cleanup.sh,forensic_audit.sh}
touch $PROJECT_ROOT/terraform/environments/dev/{main.tf,variables.tf,outputs.tf,terraform.tfvars}

echo "--- [ESTRUCTURA] Árbol de directorios creado con éxito ---"
ls -R $PROJECT_ROOT
