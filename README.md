# Demo de contenedores

Aplicación de demostración con dos partes y un pipeline de CI/CD.

- `app/frontend`: una página web servida por nginx.
- `app/backend`: una API pequeña en Python.
- `.github/workflows/pipeline.yml`: el pipeline.

## Qué hace el pipeline

Cada vez que se guarda un cambio en la carpeta `app`:

1. **Pruebas.** Revisa el código y comprueba que la aplicación responde.
2. **Construir y publicar.** Construye las imágenes, les pone el número de build y las publica en el registro.
3. **Dev.** Enciende la imagen en el ambiente de desarrollo.
4. **QA.** Enciende la misma imagen en el ambiente de pruebas.
5. **Producción.** Se detiene hasta que una persona apruebe. Después enciende la misma imagen.

La imagen es una sola. Lo único que cambia entre ambientes es la configuración que recibe.
