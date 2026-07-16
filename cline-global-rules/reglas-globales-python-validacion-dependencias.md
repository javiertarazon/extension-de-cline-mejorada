## Guardrails Globales para Python y Proyectos Similares

- Antes de editar código Python, confirma el intérprete activo del workspace o del entorno del proyecto.
- Si un import está no resuelto, verifica si el paquete existe en la venv activa antes de cambiar el código.
- Instala dependencias faltantes en la venv del proyecto y actualiza el archivo de dependencias si el proyecto lo usa.
- Corrige errores de sintaxis, shebangs rotos, imports mal escritos y rutas de módulo incorrectas en la fuente.
- No uses imports dinámicos, fallbacks o lazy loading para ocultar dependencias rotas salvo que el módulo sea realmente opcional.
- Tras cada edición, ejecuta la validación más estrecha disponible: `py_compile`, diagnóstico del editor o verificación de importación.
- En scripts de ejecución, backtests o automatizaciones, valida que el módulo arranca antes de declarar la tarea cerrada.
- No expandas el alcance hasta que el archivo y el bloque local que fallaban estén sanos.