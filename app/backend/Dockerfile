# Imagen base con versión fija (nunca "latest").
FROM python:3.12-slim

WORKDIR /app

# El proceso no corre como administrador dentro del contenedor.
RUN useradd --system --no-create-home appuser

COPY app.py .

# Valores por defecto seguros. Los reales llegan por variables al ejecutar.
# Aquí NO va ningún secreto (API_KEY se entrega desde fuera).
ENV PORT=8000 \
    APP_ENV=local \
    APP_VERSION=0.0.0

USER appuser
EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD python -c "import os,urllib.request; urllib.request.urlopen('http://127.0.0.1:%s/api/health' % os.environ.get('PORT','8000'))"

CMD ["python", "app.py"]
