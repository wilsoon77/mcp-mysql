# Reglas de operación segura con MySQL (`mcp-server-mysql`)

Estas reglas aplican a cualquier agente de IA que use este servidor MCP para consultar o administrar bases de datos MySQL.

## 1. Modo solo lectura por defecto
- Mantén deshabilitadas las operaciones de escritura y DDL en la configuración MCP (`ALLOW_INSERT_OPERATION="false"`, `ALLOW_UPDATE_OPERATION="false"`, `ALLOW_DELETE_OPERATION="false"`, `ALLOW_DDL_OPERATION="false"`), salvo que el usuario solicite explícitamente habilitarlas para una tarea puntual.
- Si alguna vez se habilitan escrituras, **nunca** ejecutes `UPDATE`, `DELETE`, `TRUNCATE`, `DROP` o `ALTER` sin mostrar primero la consulta exacta (y un `SELECT COUNT(*)` del impacto) y recibir confirmación explícita del usuario.

## 2. Protección de credenciales
- **Nunca** subas `.env`, contraseñas, tokens ni dumps reales (`.sql`, `.csv`) a Git.
- Usa variables de entorno en `mcp_config.json` o `.env` local (ignorado por `.gitignore`) y usa únicamente placeholders en documentación y ejemplos.

## 3. Consultas eficientes sobre tablas grandes
- Antes de consultar una tabla desconocida, revisa primero su estructura (`DESCRIBE` / `SHOW COLUMNS`) y conteo aproximado.
- Incluye siempre `LIMIT` (por ejemplo `LIMIT 50` o `LIMIT 100`) en consultas exploratorias para evitar saturar el contexto con miles de filas.
- Prefiere agregaciones en SQL (`COUNT`, `SUM`, `GROUP BY`) en lugar de traer todos los registros crudos al chat.
