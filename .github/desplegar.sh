#!/usr/bin/env bash
# Despliega la imagen ya publicada en un ambiente. No construye nada:
# la misma imagen recorre Dev, QA y Producción; solo cambia la configuración.
set -euo pipefail

AMBIENTE="$1"                      # dev | qa | prod
APP="demo-$AMBIENTE"

az config set extension.use_dynamic_install=yes_without_prompt --only-show-errors

echo "Desplegando la imagen $ETIQUETA en $AMBIENTE..."

az containerapp update --name "$APP" --resource-group "$GRUPO" \
  --container-name backend \
  --image "$REGISTRO/platform/demo-api:$ETIQUETA" \
  --set-env-vars APP_ENV="$AMBIENTE" APP_VERSION="$ETIQUETA" \
  --only-show-errors --output none

az containerapp update --name "$APP" --resource-group "$GRUPO" \
  --container-name frontend \
  --image "$REGISTRO/platform/demo-web:$ETIQUETA" \
  --only-show-errors --output none

DIRECCION="https://$(az containerapp show --name "$APP" --resource-group "$GRUPO" \
  --query properties.configuration.ingress.fqdn --output tsv)"

# Se espera a que la aplicación responda con la versión nueva.
for intento in $(seq 1 30); do
  RESPUESTA="$(curl --silent --max-time 5 "$DIRECCION/api/info" || true)"
  if echo "$RESPUESTA" | grep -q "\"version\": \"$ETIQUETA\""; then
    echo "La aplicación responde: $RESPUESTA"
    echo "url=$DIRECCION" >> "$GITHUB_OUTPUT"
    echo "### $AMBIENTE: imagen \`$ETIQUETA\` en $DIRECCION" >> "$GITHUB_STEP_SUMMARY"
    exit 0
  fi
  sleep 5
done

echo "El ambiente $AMBIENTE no respondió con la versión $ETIQUETA"
exit 1
