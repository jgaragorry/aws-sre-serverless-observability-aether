import json
import logging
import time

# Configuración de logging (Best Practice: Structured Logging)
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event, context):
    start_time = time.time()
    
    # Extraer información del evento
    path = event.get('path', '/')
    method = event.get('httpMethod', 'GET')
    
    logger.info(f"Petición recibida: Metodo={method}, Path={path}")

    # Simulación de lógica de negocio
    response_body = {
        "status": "success",
        "message": "Project Aether API is Online",
        "timestamp": int(start_time),
        "service": "aether-serverless-engine"
    }

    duration = (time.time() - start_time) * 1000 # Latencia en ms

    # Métrica implícita en logs para CloudWatch/Prometheus
    logger.info(f"METRIC | latency={duration}ms | status=200")

    return {
        "statusCode": 200,
        "headers": {
            "Content-Type": "application/json",
            "X-Project": "Aether"
        },
        "body": json.dumps(response_body)
    }
