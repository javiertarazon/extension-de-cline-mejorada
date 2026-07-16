# Cline Portable Backup Kit

Este kit permite respaldar y restaurar una instalacion de Cline con reglas globales, estado, MCP y configuracion de proyecto.

## Incluye

- `~/.cline/data/globalState.json`
- `~/Documentos/Cline/Rules`
- `~/Documentos/Cline/Workflows`
- `~/Documentos/Cline/Hooks`
- `~/Documentos/Cline/MCP`
- `~/.var/app/com.visualstudio.code/config/Code/User/globalStorage/saoudrizwan.claude-dev/settings/cline_mcp_settings.json`
- `.clinerules` del proyecto
- `.github/copilot-instructions.md` del proyecto
- `cip-lite/scripts/install_agent_skill_sources.sh`

## Uso

1. Crear backup:

```bash
cd tools/cline-portable-backup
chmod +x backup_cline.sh restore_cline.sh
./backup_cline.sh
```

2. Crear backup incluyendo binario de extension Cline:

```bash
./backup_cline.sh --with-extension
```

3. Restaurar en otra instalacion:

```bash
./restore_cline.sh /ruta/absoluta/al/cline_backup_YYYYMMDD_HHMMSS.tar.gz
```

## Notas

- Tras restaurar, reiniciar VS Code para que Cline recargue reglas y MCP.
- Si restauras en otra maquina, verifica rutas locales dentro de `cline_mcp_settings.json`.
- Para reinstalar skills externas del proyecto, ejecutar `cip-lite/scripts/install_agent_skill_sources.sh`.
