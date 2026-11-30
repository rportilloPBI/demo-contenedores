# Imagen base con versión fija (nunca "latest").
FROM nginx:1.27-alpine

COPY index.html /usr/share/nginx/html/index.html

# nginx reemplaza ${BACKEND_HOST} y ${BACKEND_PORT} al arrancar.
COPY default.conf.template /etc/nginx/templates/default.conf.template

# Valores por defecto seguros para trabajo local. NUNCA apuntan a producción.
ENV BACKEND_HOST=backend \
    BACKEND_PORT=8000

EXPOSE 80

# La plataforma puede saber si el contenedor está sano.
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/ || exit 1

# EXCEPCIÓN ANOTADA (punto 2 de la lista): la imagen oficial de nginx arranca
# como administrador para abrir el puerto 80 y atiende las peticiones con el
# usuario "nginx", sin privilegios. No se agrega USER aquí porque el contenedor
# dejaría de arrancar. Existe una variante sin privilegios (nginx-unprivileged)
# que se evaluará para el estándar.
