# Branch: `feature/mcp-figma`

## Descripci├│n

Esta branch integra el **servidor MCP oficial de Figma** al framework, permitiendo que el agente UX (Sally) pueda dise├▒ar interfaces directamente en Figma en tiempo real desde VS Code.

---

## Archivos modificados / agregados

| Archivo | Tipo | Descripci├│n |
|---|---|---|
| `.vscode/mcp.json` | **Nuevo** | Configuraci├│n del servidor MCP `figma-design` usando `cursor-talk-to-figma-mcp` |
| `_pda/bmm/agents/ux-designer.md` | **Modificado** | Directivas de activaci├│n del agente UX para descubrir herramientas Figma MCP y leer el `CHANNEL` desde `.env` |
| `.github/agents/pda-agent-bmm-ux-designer.agent.md` | **Modificado** | Descripci├│n actualizada del agente para incluir "Figma live design via MCP"; se removi├│ restricci├│n de `tools` para permitir acceso a MCP |
| `_pda/_config/custom/.env.example` | **Nuevo** | Plantilla con la variable `CHANNEL` necesaria para la conexi├│n |
| `.gitignore` | **Modificado** | Se agreg├│ `.env` para proteger credenciales |

---

## C├│mo utilizar el servidor MCP de Figma

### Prerrequisitos

1. **Figma Desktop** instalado y corriendo
2. **Node.js** (v18+) instalado (necesario para `npx`)
3. **Plugin MCP Bridge** activo en Figma Desktop

### Configuraci├│n paso a paso

#### 1. Obtener el Channel ID de Figma

1. Abr├¡ **Figma Desktop**
2. Abr├¡ el archivo de dise├▒o donde quer├®s trabajar
3. Activ├í el **plugin MCP Bridge** (Dev Mode > Plugins > MCP Bridge)
4. El plugin te mostrar├í un **Channel ID** ÔÇö copialo

#### 2. Configurar la variable de entorno

1. Copi├í el archivo de ejemplo:
   ```bash
   cp _pda/_config/custom/.env.example .env
   ```
2. Edit├í `.env` y reemplaz├í el valor placeholder con tu Channel ID real:
   ```env
   CHANNEL=tu-channel-id-de-figma
   ```

#### 3. Verificar que el servidor MCP est├í configurado

El archivo `.vscode/mcp.json` ya contiene la configuraci├│n necesaria:

```json
{
  "servers": {
    "figma-design": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "cursor-talk-to-figma-mcp"]
    }
  }
}
```

VS Code detectar├í autom├íticamente este servidor al abrir el workspace.

#### 4. Activar el agente UX (Sally)

1. En VS Code Copilot Chat, activ├í el modo/agente **UX Designer (Sally)**
2. Sally autom├íticamente:
   - Descubrir├í las herramientas MCP de Figma disponibles
   - Leer├í la variable `CHANNEL` desde `.env`
   - Mostrar├í el estado de conexi├│n ("Figma Live Design CONECTADO" o advertencia si hay problemas)
3. Us├í la opci├│n **[FD] Figma Live Design** del men├║ para empezar a dise├▒ar

### Herramientas MCP disponibles

Una vez conectado, Sally puede usar herramientas como:

- `create_rectangle`, `create_frame`, `create_text` ÔÇö crear elementos
- `set_fill_color`, `move_node` ÔÇö modificar elementos
- Y todas las dem├ís herramientas expuestas por el servidor `figma-design`

### Soluci├│n de problemas

| Problema | Soluci├│n |
|---|---|
| "Figma MCP server no detectado" | Verific├í que el servidor `figma-design` est├® corriendo: VS Code > MCP: List Servers |
| "CHANNEL variable missing from .env" | Cre├í el archivo `.env` a partir de `_pda/_config/custom/.env.example` con tu Channel ID |
| Las herramientas no responden | Verific├í que el plugin MCP Bridge est├® activo en Figma Desktop y que el Channel ID sea correcto |
| Error de `npx` | Verific├í que Node.js (v18+) est├® instalado y en el PATH |

---

## Notas t├®cnicas

- El agente UX **nunca pedir├í el Channel ID al usuario** ÔÇö siempre lo lee del archivo `.env` (step 4b de activaci├│n)
- El archivo `.env` est├í excluido del repositorio v├¡a `.gitignore` para proteger credenciales
- Si Figma MCP no est├í disponible, el agente UX sigue funcionando normalmente para tareas de UX sin dise├▒o en vivo
