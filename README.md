# 🌌 Aether SRE: Serverless Observability Ecosystem

> **Transformando el "No Data" en Inteligencia Operacional con Cero Desperdicio.**

<div align="center">

[![AWS](https://img.shields.io/badge/AWS-Serverless-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white)](https://aws.amazon.com/)
[![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Grafana](https://img.shields.io/badge/Grafana-Observability-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://grafana.com/)
[![Prometheus](https://img.shields.io/badge/Prometheus-Metrics-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)](https://prometheus.io/)
[![Docker](https://img.shields.io/badge/Docker-Stack-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![FinOps](https://img.shields.io/badge/FinOps-Zero_Waste-2ecc71?style=for-the-badge&logo=amazonaws&logoColor=white)](#-reporte-de-costos-finops)
[![Cost](https://img.shields.io/badge/Costo_Total-0.06_USD-27ae60?style=for-the-badge&logo=amazonwebservices&logoColor=white)](#-reporte-de-costos-finops)

---

[🎯 Alcance](#-alcance-del-laboratorio) · [🏗️ Arquitectura](#️-arquitectura-y-flujo-de-telemetría) · [💰 FinOps](#-reporte-de-costos-finops) · [🛡️ Zero Waste](#️-finops--limpieza-forense-zero-waste) · [📋 Troubleshooting](#-registro-de-desafíos-troubleshooting) · [📬 Contacto](#-contacto)

</div>

---

## 🎯 Alcance del Laboratorio

Este ecosistema técnico despliega una arquitectura **Serverless de Grado Productivo** mediante **Infrastructure-as-Code (IaC)**. El enfoque principal no es solo el despliegue, sino la **Observabilidad Profunda** y la **Eficiencia de Costos (FinOps)**, garantizando que cada recurso sea monitoreado desde su nacimiento hasta su destrucción definitiva.

### ✨ ¿Qué ganamos con este Lab?

| Pilar | Descripción |
|---|---|
| 👁️ **Visibilidad 360°** | Implementación de las Golden Signals (Latencia, Invocaciones y Errores) en tiempo real |
| 🔁 **Idempotencia Garantizada** | Provisionamiento automático de Dashboards y Data Sources sin intervención manual |
| 💸 **Cultura de Costos** | Auditoría forense para mantener una "Huella Cero" en la nube |
| 🛡️ **Resiliencia SRE** | Resolución de conflictos críticos de red, permisos IAM y esquemas JSON |

---

## 🏗️ Arquitectura y Flujo de Telemetría

El siguiente diagrama detalla el viaje de un dato desde el evento del usuario hasta la alerta visual en el centro de comando.

```mermaid
graph TD
    subgraph AWS ["☁️ AWS Cloud — Serverless"]
        A([👤 User Request]) --> B[🌐 API Gateway]
        B --> C[ƛ Lambda Function]
        C --> D[(📊 CloudWatch Metrics)]
    end

    subgraph Docker ["🐳 Local Monitoring Stack — Docker"]
        E[🔌 CW Exporter] -->|Pull Metrics| D
        F[🔥 Prometheus] -->|Scrape /metrics| E
        G[🖼️ Grafana] -->|PromQL Query| F
    end

    subgraph SRE ["🚨 SRE Insight — Alerting Layer"]
        G --> H{⚡ Threshold Check}
        H -->|Latency > 3.0ms| J[🔴 CRITICAL]
        H -->|Latency > 2.5ms| I[🟡 WARNING]
        H -->|Latency < 2.5ms| K[🟢 HEALTHY]
    end

    style AWS fill:#1a1a2e,stroke:#FF9900,stroke-width:2px,color:#fff
    style Docker fill:#1a1a2e,stroke:#2496ED,stroke-width:2px,color:#fff
    style SRE fill:#1a1a2e,stroke:#e74c3c,stroke-width:2px,color:#fff
    style J fill:#e74c3c,stroke:#c0392b,stroke-width:2px,color:#fff
    style I fill:#f1c40f,stroke:#d4ac0d,stroke-width:2px,color:#000
    style K fill:#2ecc71,stroke:#27ae60,stroke-width:2px,color:#fff
```

### 🔍 Guía de Lectura del Diagrama

1. **Ingesta** — Las peticiones activan la Lambda, que deposita métricas de duración e invocaciones en CloudWatch.
2. **Extracción (ETL)** — El CloudWatch Exporter actúa como puente, traduciendo métricas propietarias de AWS al formato **OpenMetrics**.
3. **Visualización Inteligente** — Grafana aplica **Thresholds automáticos**: si la latencia sube por un Cold Start, el dashboard avisa visualmente el cambio de estado.

---

## 💰 Reporte de Costos FinOps

Gracias a las herramientas de `aws-finops-sentinel`, se validó la eficiencia económica del laboratorio:

<div align="center">

| Métrica | Valor |
|---|---|
| 💵 **Costo Total Acumulado** | `0.06 USD` |
| 📅 **Día de mayor gasto** | `2026-03-03` — `0.04 USD` (pruebas de carga) |
| 🔍 **Origen del gasto** | `USE1-APIRequest` — ráfagas de tráfico para validar telemetría |
| 🧟 **Zombie Hunter** | ✅ `0` recursos huérfanos en todas las regiones |

</div>

> **Regiones auditadas:** `us-east-1` · `eu-west-1` · `ap-south-1` y más — barrido global exitoso.

---

## 🛡️ FinOps & Limpieza Forense (Zero Waste)

Para un SRE, el éxito termina cuando la factura llega a **$0.00**. Hemos desarrollado una suite de limpieza exhaustiva:

```
📦 cleanup-suite/
├── 🪖 cleanup_debris.sh     → V2.0 — Purga Log Groups, versiones Lambda, capas e ENIs zombis
├── 🔬 forensic_audit.sh     → Barrido de 5 puntos clave para confirmar cero cadáveres tecnológicos
└── 🗑️  cleanup_backend.sh   → Elimina bucket S3 de estados y tabla DynamoDB de locks (reset total)
```

---

## 📋 Registro de Desafíos (Troubleshooting)

Durante la ejecución se superaron los siguientes bloqueos:

| # | Desafío | Solución |
|---|---|---|
| 1 | **Metric Latency** | Ráfaga de tráfico sintético (150+ requests) para "despertar" la ingesta de CloudWatch |
| 2 | **YAML Fix** | Corrección de indentación en la inyección de credenciales para el exportador |
| 3 | **Dashboard Provisioning** | Reestructuración de JSONs para cumplir con los requisitos de título y umbrales de Grafana |

---

## 📬 Contacto

¿Buscas optimizar tu stack de observabilidad o reducir costos en la nube? ¡Conectemos!

<div align="center">

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Perfil-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/tu-perfil)
[![GitHub](https://img.shields.io/badge/GitHub-Repositorio-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/tu-perfil)
[![WhatsApp](https://img.shields.io/badge/WhatsApp-%2B56_9_5674_4034-25D366?style=for-the-badge&logo=whatsapp&logoColor=white)](https://wa.me/56956744034)

---

*Este proyecto es parte de la serie **Aether SRE** — Ingeniería de Confiabilidad de Sistemas.*

</div>
