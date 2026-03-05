# 📖 Runbook: Operación Maestro Aether SRE

> **Guía de Despliegue, Monitoreo y Purga de Infraestructura Serverless.**

<div align="center">

[![AWS CLI](https://img.shields.io/badge/AWS_CLI-Requerido-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white)](#-requisitos-previos)
[![Terraform](https://img.shields.io/badge/Terraform-v1.5+-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](#-fase-2-despliegue-de-infraestructura-iac)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](#-fase-3-stack-de-monitoreo-docker)
[![Grafana](https://img.shields.io/badge/Grafana-localhost:3000-F46800?style=for-the-badge&logo=grafana&logoColor=white)](#-fase-3-stack-de-monitoreo-docker)
[![WSL2](https://img.shields.io/badge/WSL2-Linux-0078D4?style=for-the-badge&logo=linux&logoColor=white)](#-requisitos-previos)
[![FinOps](https://img.shields.io/badge/FinOps-Zero_Waste-2ecc71?style=for-the-badge&logo=amazonaws&logoColor=white)](#️-fase-5-auditoría-y-limpieza-finops)

---

[🛠️ Requisitos](#-requisitos-previos) · [🚀 Despliegue](#-fase-2-despliegue-de-infraestructura-iac) · [📊 Monitoreo](#-fase-3-stack-de-monitoreo-docker) · [🧹 Limpieza](#️-fase-5-auditoría-y-limpieza-finops)

</div>

---

## 🏗️ Flujo Lógico de Operación

El siguiente diagrama describe el ciclo de vida completo que garantiza el éxito del laboratorio:

```mermaid
graph LR
    A([🔧 Init Backend]) --> B[🏗️ Terraform Apply]
    B --> C[🐳 Docker Up]
    C --> D[🔥 Traffic Burst]
    D --> E[📊 Observe & Alert]
    E --> F[💣 Terraform Destroy]
    F --> G[🧹 Debris Cleanup]
    G --> H{🔬 Forensic Audit}
    H -->|✅ Limpio| I([🏁 Fin del Lab])
    H -->|⚠️ Zombi detectado| G

    style A fill:#1a1a2e,stroke:#7B42BC,stroke-width:2px,color:#fff
    style B fill:#1a1a2e,stroke:#7B42BC,stroke-width:2px,color:#fff
    style C fill:#1a1a2e,stroke:#2496ED,stroke-width:2px,color:#fff
    style D fill:#1a1a2e,stroke:#FF9900,stroke-width:2px,color:#fff
    style E fill:#1a1a2e,stroke:#F46800,stroke-width:2px,color:#fff
    style F fill:#1a1a2e,stroke:#e74c3c,stroke-width:2px,color:#fff
    style G fill:#1a1a2e,stroke:#e74c3c,stroke-width:2px,color:#fff
    style H fill:#1a1a2e,stroke:#e74c3c,stroke-width:2px,color:#fff
    style I fill:#1a1a2e,stroke:#2ecc71,stroke-width:2px,color:#fff
```

---

## 🛠️ Requisitos Previos

| Herramienta | Versión | Descripción |
|---|---|---|
| ![AWS](https://img.shields.io/badge/-AWS_CLI-FF9900?logo=amazon-aws&logoColor=white&style=flat-square) | Latest | Configurado con permisos de Administrador |
| ![Terraform](https://img.shields.io/badge/-Terraform-7B42BC?logo=terraform&logoColor=white&style=flat-square) | v1.5+ | Instalado y funcional |
| ![Docker](https://img.shields.io/badge/-Docker_&_Compose-2496ED?logo=docker&logoColor=white&style=flat-square) | Latest | Para el stack de observabilidad local |
| ![Linux](https://img.shields.io/badge/-WSL2_/_Linux-0078D4?logo=linux&logoColor=white&style=flat-square) | — | Entorno de ejecución de scripts `.sh` |

---

## 🚀 Fase 1: Inicialización del Backend

> **Objetivo:** Establecer el "Cimiento" donde se guardará el estado de la nube.

**1.** Asegúrese de que los scripts tengan permisos de ejecución:

```bash
chmod 750 scripts/*.sh
```

**2.** Ejecute el script de configuración:

```bash
./scripts/setup_backend.sh
```

- **Resultado:** Se crea un **Bucket S3** y una tabla **DynamoDB** para el bloqueo de estados.

---

## 🏗️ Fase 2: Despliegue de Infraestructura (IaC)

> **Objetivo:** Levantar la API y la Lambda en AWS de forma automatizada.

**1.** Navegue al directorio de desarrollo:

```bash
cd terraform/environments/dev
```

**2.** Ejecute el despliegue:

```bash
terraform init
terraform apply -auto-approve
```

**3.** ⚠️ **Importante:** Copie la `api_url` que aparecerá en los outputs finales.

---

## 📊 Fase 3: Stack de Monitoreo (Docker)

> **Objetivo:** Activar el centro de comando local.

**1.** Inicie los servicios de monitoreo:

```bash
cd ../../../monitoring
docker compose up -d
```

**2.** Acceso a los servicios:

| Servicio | URL | Credenciales |
|---|---|---|
| 🖼️ Grafana | `http://localhost:3000` | `admin / admin` |
| 🔥 Métricas Raw | `http://localhost:9106/metrics` | — |

---

## 🔥 Fase 4: Generación de Tráfico e Ingesta

> **Objetivo:** Forzar la aparición de datos en los paneles vacíos.

**1.** Envíe una ráfaga de **150 peticiones** (invocaciones exitosas y errores forzados):

```bash
API_URL=$(terraform -chdir=../terraform/environments/dev output -raw api_url)
for i in {1..150}; do curl -s -o /dev/null "$API_URL/health"; echo -n "🚀"; done
```

**2.** **Validación:** Verifique que la gráfica de latencia muestre el **Cold Start** inicial y luego se estabilice.

---

## 🛡️ Fase 5: Auditoría y Limpieza (FinOps)

> **Objetivo:** Regresar la cuenta de AWS a **$0.00** de costo.

**1.** Destruir infraestructura:

```bash
terraform -chdir=../terraform/environments/dev destroy -auto-approve
```

**2.** Purga de escombros (Log Groups / ENIs):

```bash
./scripts/cleanup_debris.sh
```

> 📝 Este paso elimina los logs que Terraform deja atrás por defecto.

**3.** Auditoría forense final:

```bash
./scripts/forensic_audit.sh
```

> ✅ **Criterio de Éxito:** Los 5 puntos de la auditoría deben marcar `✅ Limpio`.

---

## 📋 Tabla de Resolución de Problemas (SRE)

| Problema | Causa Probable | Solución |
|---|---|---|
| 📉 Grafana `"No Data"` | Delay de CloudWatch (1-3 min) | Envíe más tráfico con el loop de la Fase 4 |
| 🔴 Error de YAML | Indentación incorrecta | Verifique espacios en `docker-compose.yml` — no use Tabs |
| 🧟 Zombis en Auditoría | Recursos no rastreados | Ejecute `cleanup_debris.sh` nuevamente |

---

<div align="center">

**¿Necesitas ayuda?**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Perfil-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/tu-perfil)
[![GitHub](https://img.shields.io/badge/GitHub-Repositorio-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/tu-perfil)
[![WhatsApp](https://img.shields.io/badge/WhatsApp-%2B56_9_5674_4034-25D366?style=for-the-badge&logo=whatsapp&logoColor=white)](https://wa.me/56956744034)

---

*Este Runbook garantiza una operación segura y profesional del ecosistema **Aether SRE**.*

</div>
