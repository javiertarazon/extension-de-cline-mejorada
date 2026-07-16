# v1.0.0 - Cline Mejorada

Release inicial con empaquetado completo y restauracion reproducible.

## Incluye

- Kit portable de backup/restore de Cline.
- Reglas globales activas para autonomia y guardrails de validacion.
- Configuracion MCP global y estado global exportados.
- Artefactos de backup:
  - cline_backup_20260715_210249.tar.gz
  - cline_backup_20260715_210334.tar.gz
- Verificacion de integridad con SHA256SUMS.txt.

## Verificacion

Comprobar integridad:

```bash
sha256sum -c SHA256SUMS.txt
```

## Restauracion

```bash
cd cline-portable-backup
chmod +x restore_cline.sh
./restore_cline.sh /ruta/al/cline_backup_20260715_210334.tar.gz
```
