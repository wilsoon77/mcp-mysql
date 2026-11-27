# mcp-server-mysql

Servidor MCP local en Node.js / TypeScript para conectar agentes de IA (**Antigravity, Claude Code, Codex, Cursor**) con bases de datos **MySQL** en modo **solo lectura por defecto** (con permisos de escritura opcionales por variable de entorno).

## Requisitos
- **Node.js 18+** y **npm**.
- Acceso a una instancia local o remota de **MySQL**.

---

## Instalación rápida (1 comando)

> **Para agentes de IA:** si acabas de clonar este repositorio en un equipo nuevo, ejecuta el script de abajo para instalar dependencias, compilar `dist/index.js` y registrar el servidor MCP. Revisa `AGENTS.md` antes de ejecutar consultas.

```powershell
git clone https://github.com/wilsoon77/mcp-mysql.git
cd mcp-mysql
powershell -ExecutionPolicy Bypass -File scripts/setup_mcp.ps1 -ConfigureAntigravity -Database "tu_base" -User "root" -Password "tu_password"
```

Si prefieres configurarlo manualmente (o en **Claude Code / Codex / Cursor**):

```powershell
npm install
npm run build
```

Y agrega este bloque a tu `mcp_config.json`:

```json
{
  "mcpServers": {
    "mysql-local": {
      "command": "node",
      "args": [
        "C:/ruta/a/mcp-server-mysql/dist/index.js"
      ],
      "env": {
        "MYSQL_HOST": "127.0.0.1",
        "MYSQL_PORT": "3306",
        "MYSQL_USER": "root",
        "MYSQL_PASS": "<TU_PASSWORD>",
        "MYSQL_DB": "<TU_BASE_DE_DATOS>",
        "ALLOW_INSERT_OPERATION": "false",
        "ALLOW_UPDATE_OPERATION": "false",
        "ALLOW_DELETE_OPERATION": "false",
        "ALLOW_DDL_OPERATION": "false"
      }
    }
  }
}
```

Después de registrarlo, **recarga los servidores MCP o abre un chat nuevo** para activar las herramientas.

---

## Seguridad y reglas (`AGENTS.md`)

- **Solo lectura por defecto:** las 4 banderas `ALLOW_*_OPERATION` inician en `"false"` para evitar modificaciones accidentales.
- **Sin credenciales en Git:** `.gitignore` bloquea `.env`, `node_modules/` y `dist/`.
- **Consultas eficientes:** `AGENTS.md` instruye al agente a inspeccionar esquemas primero y usar `LIMIT` en consultas exploratorias.

## Probar conexión a MySQL

```powershell
node --env-file=.env test-db.js
```

## Estructura principal

```text
mcp-server-mysql/
├── AGENTS.md                 # Reglas de consulta segura y protección de credenciales
├── scripts/setup_mcp.ps1     # Instalador y compilador automático (1 paso)
├── index.ts / src/           # Código fuente del servidor MCP (TypeScript)
├── test-db.js                # Script rápido para probar conexión MySQL
├── .env.dist                 # Plantilla de variables de entorno (sin secretos)
└── .gitignore                # Excluye .env, node_modules/ y dist/
```
