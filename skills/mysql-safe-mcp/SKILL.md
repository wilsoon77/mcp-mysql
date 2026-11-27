---
name: mysql-safe-mcp
description: Connect AI coding agents to local or remote MySQL databases in read-only mode by default via MCP. Inspect schemas, run bounded exploratory queries, diagnose slow queries with EXPLAIN, and audit data integrity safely without risking accidental writes. Use when asked to query MySQL, inspect database tables, analyze production/staging data, debug SQL queries, or set up a safe MySQL MCP server.
license: MIT
compatibility: Requires Node.js 18+ and access to a local or remote MySQL instance. Works with Claude Code, Cursor, Codex, Antigravity, and other MCP clients.
metadata:
  author: wilsoon77
  version: "1.0.0"
---

# MySQL Safe MCP Workflow

Follow this procedure whenever connecting to or querying a MySQL database through MCP.

## 1. Verify or Bootstrap the MCP Connection
If the MySQL MCP tools are not yet active in the session:
1. Confirm Node.js 18+ is installed (`node -v`).
2. Run the project's setup script or build locally:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/setup_mcp.ps1 -ConfigureAntigravity -Database "<db>" -User "<user>" -Password "<pass>"
   ```
   Or manually:
   ```bash
   npm install && npm run build
   ```
3. Ensure all write flags default to read-only in the MCP client config:
   - `ALLOW_INSERT_OPERATION="false"`
   - `ALLOW_UPDATE_OPERATION="false"`
   - `ALLOW_DELETE_OPERATION="false"`
   - `ALLOW_DDL_OPERATION="false"`
4. Reload the MCP server so the database tools are registered.

## 2. Schema-First Exploration
Never query an unfamiliar table blindly:
1. List tables (`SHOW TABLES;`) and inspect target columns (`DESCRIBE <table>;` or `SHOW CREATE TABLE <table>;`).
2. Check approximate row volume before running heavy scans:
   ```sql
   SELECT table_name, table_rows
   FROM information_schema.tables
   WHERE table_schema = DATABASE()
   ORDER BY table_rows DESC;
   ```

## 3. Token-Safe Query Rules
- Always include `LIMIT 50` (or `LIMIT 100`) on exploratory `SELECT` queries.
- Select explicit columns instead of `SELECT *` on wide tables.
- Push aggregations (`COUNT`, `SUM`, `AVG`, `GROUP BY`, `HAVING`) into SQL rather than fetching raw rows into context.
- For slow-query debugging, run `EXPLAIN` or `EXPLAIN ANALYZE` before recommending indexes.

## 4. Write Safety Guardrails
- Keep read-only mode enabled unless the user explicitly asks to modify data.
- Before executing any `UPDATE`, `DELETE`, `TRUNCATE`, `DROP`, or `ALTER` (when write flags are explicitly enabled):
  1. Run a `SELECT COUNT(*)` with the exact same `WHERE` clause to preview affected rows.
  2. Show the exact SQL statement and row count to the user and wait for explicit confirmation.
- Never commit `.env` files, real passwords, or raw SQL/CSV data dumps to Git.

## 5. Output Format
When answering database questions:
1. State the exact SQL query executed.
2. Present results in a compact Markdown table or bullet summary.
3. Highlight any schema issues (missing indexes, unexpected NULLs, orphan foreign keys) if spotted.
