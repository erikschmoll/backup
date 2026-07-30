# README ÔÇö Branch `feature/mcp-azure-devops`

## Resumen

Esta rama integra el servidor MCP (Model Context Protocol) de **Azure DevOps** con los agentes PDA del framework, permitiendo que los agentes PM, SM y DEV gestionen work items (├ëpicas, Historias de Usuario, Tareas) directamente desde VS Code sin salir del flujo de trabajo.

---

## ├ìndice

1. [Infraestructura MCP creada](#1-infraestructura-mcp-creada)
2. [Agentes modificados](#2-agentes-modificados)
3. [Detalle paso a paso](#3-detalle-paso-a-paso)
4. [Distribuci├│n de responsabilidades](#4-distribuci├│n-de-responsabilidades)
5. [Configuraci├│n para nuevos desarrolladores](#5-configuraci├│n-para-nuevos-desarrolladores)
6. [Archivos creados y modificados](#6-archivos-creados-y-modificados)

---

## 1. Infraestructura MCP creada

### 1.1 Servidor MCP Azure DevOps

Se configur├│ el paquete oficial de Microsoft [`@azure-devops/mcp`](https://www.npmjs.com/package/@azure-devops/mcp) (v2.4.0) como servidor MCP en VS Code. Este servidor expone ~80 herramientas que permiten interactuar con Azure DevOps (work items, queries, boards, repos, pipelines, etc.).

- **Autenticaci├│n**: Interactiva (browser-based Azure AD login, sin necesidad de PAT)
- **Organizaci├│n**: Configurada v├¡a `.env` (no hardcodeada)
- **Proyecto**: Configurado v├¡a `.env`

### 1.2 Archivos de infraestructura

| Archivo | Prop├│sito |
|---------|-----------|
| `.vscode/mcp.json` | Configuraci├│n del servidor MCP para VS Code. Apunta al wrapper script |
| `_pda/_config/custom/scripts/start-azure-devops-mcp.js` | Wrapper Node.js que lee `.env` y lanza el servidor MCP con los argumentos correctos |
| `_pda/_config/custom/.env.example` | Plantilla con las variables requeridas (committed al repo) |
| `.env` | Variables reales de configuraci├│n (git-ignored, cada dev crea el suyo) |
| `.gitignore` | Actualizado para excluir `.env`, `node_modules/`, archivos de OS |

### 1.3 Configuraci├│n del servidor MCP (`.vscode/mcp.json`)

```json
{
  "servers": {
    "azure-devops": {
      "type": "stdio",
      "command": "node",
      "args": ["_pda/_config/custom/scripts/start-azure-devops-mcp.js"]
    }
  }
}
```

### 1.4 Wrapper script (`_pda/_config/custom/scripts/start-azure-devops-mcp.js`)

El wrapper:
1. Lee el archivo `.env` de la ra├¡z del proyecto
2. Extrae `AZURE_DEVOPS_ORG` y `AZURE_DEVOPS_PROJECT`
3. Lanza `npx -y @azure-devops/mcp@latest <org> --authentication interactive --domains all`
4. Usa `shell: true` en `spawn()` para compatibilidad con Windows (fix EINVAL)

### 1.5 Variables de entorno (`_pda/_config/custom/.env.example`)

```env
# Azure DevOps MCP Configuration
AZURE_DEVOPS_ORG=tu-organizacion
AZURE_DEVOPS_PROJECT=tu-proyecto
```

---

## 2. Agentes modificados

Se modificaron **3 agentes PDA** y sus correspondientes archivos de registro en `.github/agents/`:

| Agente | Archivo principal | Archivo `.agent.md` |
|--------|-------------------|---------------------|
| **PM (John)** | `_pda/bmm/agents/pm.md` | `.github/agents/pda-agent-bmm-pm.agent.md` |
| **SM (Bob)** | `_pda/bmm/agents/sm.md` | `.github/agents/pda-agent-bmm-sm.agent.md` |
| **DEV (Amelia)** | `_pda/bmm/agents/dev.md` | `.github/agents/pda-agent-bmm-dev.agent.md` |

---

## 3. Detalle paso a paso

### Paso 1 ÔÇö Configuraci├│n del servidor MCP

1. Se cre├│ `.vscode/mcp.json` con la configuraci├│n del servidor
2. Se investig├│ el paquete npm correcto: `@azure-devops/mcp` (oficial de Microsoft)
3. Se cre├│ el wrapper `_pda/_config/custom/scripts/start-azure-devops-mcp.js` para leer `.env` y lanzar el servidor
4. Se cre├│ `.env` y `_pda/_config/custom/.env.example` para manejar la configuraci├│n de forma segura
5. Se actualiz├│ `.gitignore` para excluir `.env`

**Problemas resueltos:**
- Paquete npm incorrecto inicialmente (`@anthropic-ai/azure-devops-mcp-server` no existe) ÔåÆ corregido a `@azure-devops/mcp`
- El CLI requiere la organizaci├│n como argumento posicional, no como variable de entorno
- `${input:azureDevOpsOrg}` de VS Code no se resolv├¡a en `args` ÔåÆ soluci├│n: wrapper con `.env`
- Error `spawn EINVAL` en Windows ÔåÆ soluci├│n: `shell: true` en `child_process.spawn()`

### Paso 2 ÔÇö Integraci├│n del agente SM (Bob)

Se a├▒adieron al Scrum Master las siguientes capacidades Azure DevOps:

- **[ACS] Crear Historia de Usuario**: Crea User Stories en el board, permite vincular a ├ëpicas existentes
- **[ACT] Crear Task/Subtask**: Crea tareas vinculadas como child de una User Story
- **[AVB] Ver y gestionar Backlog**: Consulta work items agrupados por tipo y estado, permite filtrar y modificar

Cambios t├®cnicos:
- Se a├▒adi├│ `<handler type="action">` al `menu-handlers`
- Se a├▒adieron 3 items al men├║ con sus correspondientes prompts
- Cada prompt incluye bloque PRERREQUISITO para verificar herramientas MCP y leer `.env`

### Paso 3 ÔÇö Integraci├│n del agente DEV (Amelia)

Se a├▒adieron al Developer las siguientes capacidades Azure DevOps:

- **[AUT] Actualizar estado de Tasks**: Cambia estados (New ÔåÆ Active ÔåÆ Closed), actualiza horas
- **[AMT] Ver mis Tasks asignadas**: Consulta tasks agrupadas por estado, ofrece acciones r├ípidas

**Decisi├│n de dise├▒o**: El agente DEV **NO** crea work items ÔÇö esa responsabilidad es del SM. DEV solo visualiza y actualiza estados.

Cambios t├®cnicos:
- Se a├▒adi├│ `<handler type="action">` al `menu-handlers`
- Se a├▒adieron 2 items al men├║ con sus correspondientes prompts

### Paso 4 ÔÇö Integraci├│n del agente PM (John)

Se a├▒adieron al Product Manager las siguientes capacidades Azure DevOps:

- **[ACE] Crear ├ëpica**: Crea Epics con objetivo de negocio y criterios de ├®xito, ofrece crear historias vinculadas
- **[ACS] Crear Historia de Usuario**: Crea User Stories, permite vincular a ├ëpicas existentes
- **[AVB] Ver y gestionar Backlog**: Consulta y gesti├│n del backlog completo

Cambios t├®cnicos:
- Se a├▒adi├│ `<handler type="action">` al `menu-handlers`
- Se a├▒adieron 3 items al men├║ con sus correspondientes prompts

### Paso 5 ÔÇö Eliminaci├│n del whitelist de tools

Se descubri├│ que el campo `tools` en los archivos `.agent.md` act├║a como **whitelist**: si est├í presente, el agente SOLO puede usar las herramientas listadas. Como `mcp:azure-devops` no es un valor v├ílido para ese campo, los agentes no pod├¡an acceder a las herramientas MCP.

**Soluci├│n**: Se elimin├│ el campo `tools` de los 3 archivos `.agent.md`, permitiendo que los agentes accedan a TODAS las herramientas disponibles, incluyendo las del servidor MCP.

### Paso 6 ÔÇö Eliminaci├│n de valores hardcodeados

Se corrigieron todos los prompts de los 3 agentes para que **no contengan** la organizaci├│n ni el proyecto hardcodeados. En su lugar, cada prompt instruye al agente a leer `{project-root}/.env` como primer paso para obtener `AZURE_DEVOPS_ORG` y `AZURE_DEVOPS_PROJECT`.

### Paso 7 ÔÇö Verificaci├│n MCP obligatoria en activaci├│n

Se a├▒adi├│ a los **3 agentes** un nuevo paso obligatorio de activaci├│n que:

1. Revisa la lista de tools disponibles buscando herramientas con "work_item", "work-item" o "azure" en su nombre
2. Si las encuentra: confirma que el servidor MCP est├í operativo
3. Si NO las encuentra: informa al usuario inmediatamente con instrucciones de soluci├│n
4. Incluye en el saludo el estado de conexi├│n MCP (Ô£à conectado / ÔØî no disponible)

### Paso 8 ÔÇö Ciclo de vida Azure DevOps para DEV

Se a├▒adi├│ al agente DEV (Amelia) un **ciclo de vida obligatorio** para work items:

| Evento | Acci├│n en Azure DevOps |
|--------|------------------------|
| Al tomar una historia ({story_type}) | Cambiar estado a **{state_active_story}** (autom├ítico) |
| Al iniciar cada tarea (Task) | Cambiar estado a **{state_active_task}** (autom├ítico) |
| Al completar cada tarea | **Solicitar aprobaci├│n del usuario** ÔåÆ Cambiar estado a **{state_closed_task}** + **Comentar** el work item |
| Al finalizar la historia | **Solicitar aprobaci├│n del usuario** ÔåÆ Cambiar estado de la {story_type} a **{state_closed_story}** |

Este ciclo se reforz├│ en 3 lugares del agente DEV:
- Paso de activaci├│n dedicado (step 6)
- Condici├│n adicional en el paso de marcado de tareas `[x]` (step 8)
- Regla expl├¡cita en la secci├│n `<rules>`

### Paso 9 ÔÇö Aprobaci├│n obligatoria del usuario para cierre de work items

Se a├▒adi├│ una **salvaguarda de seguridad** al agente DEV: el cierre de tareas e historias en Azure DevOps **requiere aprobaci├│n expl├¡cita del usuario**. El agente NO puede cerrar work items por su cuenta.

**Flujo de cierre (tareas e historias):**
1. El agente presenta un resumen del trabajo realizado
2. Pregunta expl├¡citamente: "┬┐Apruebas cerrar [ID] - [T├¡tulo]?"
3. Solo tras confirmaci├│n afirmativa del usuario, procede al cierre
4. Si el usuario no aprueba, el work item permanece en su estado actual

**Activar (Active) sigue siendo autom├ítico** ÔÇö no requiere aprobaci├│n. Esto permite que el agente trabaje de forma fluida sin interrupciones al iniciar trabajo, pero garantiza supervisi├│n humana al completar/cerrar.

Este requisito se reforz├│ en los mismos 3 puntos del agente DEV:
- Step 6: instrucci├│n expl├¡cita de pedir aprobaci├│n antes de cerrar
- Step 8: condici├│n de aprobaci├│n del usuario para marcar `[x]`
- Rules: regla que proh├¡be cerrar sin aprobaci├│n expl├¡cita

### Paso 10 ÔÇö Soporte multi-proceso: Agile y Scrum

Se detect├│ que los 3 agentes ten├¡an tipos de work item y estados **hardcodeados** para el proceso Agile (`User Story`, `Active`, `Closed`), lo que hac├¡a la integraci├│n **incompatible con proyectos Scrum** (`Product Backlog Item`, `Committed`, `Done`, `In Progress`, etc.).

**Soluci├│n**: Se implement├│ un sistema de mapeo basado en la variable `AZURE_DEVOPS_PROCESS` del `.env`.

#### Nueva variable de entorno

```env
# Tipo de proceso del proyecto Azure DevOps: "agile" o "scrum"
AZURE_DEVOPS_PROCESS=agile
```

#### Mapeo de proceso

| Variable | Agile | Scrum |
|----------|-------|-------|
| `{story_type}` | User Story | Product Backlog Item |
| `{state_active_story}` | Active | Committed |
| `{state_closed_story}` | Closed | Done |
| `{state_new_task}` | New | To Do |
| `{state_active_task}` | Active | In Progress |
| `{state_closed_task}` | Closed | Done |

#### Cambios por agente

- **PM (John)**: El mapeo se carga en el step de verificaci├│n MCP. Los prompts de crear historia y ver backlog usan `{story_type}` y estados din├ímicos.
- **SM (Bob)**: Mismo patr├│n. Los prompts de crear historia, crear task y ver backlog usan el mapeo. Las tasks se vinculan a `{story_type}` en estado `{state_active_story}`.
- **DEV (Amelia)**: El mapeo se carga en el step del ciclo de vida. Todo el lifecycle, reglas y prompts de actualizaci├│n/consulta usan estados din├ímicos.

Para cambiar de proceso, solo se modifica `AZURE_DEVOPS_PROCESS=scrum` en el `.env`. No se requiere ning├║n otro cambio.

---

## 4. Distribuci├│n de responsabilidades

| Capacidad | PM (John) | SM (Bob) | DEV (Amelia) |
|-----------|:---------:|:--------:|:------------:|
| Crear ├ëpicas | Ô£à | ÔÇö | ÔÇö |
| Crear Historias de Usuario | Ô£à | Ô£à | ÔÇö |
| Crear Tasks/Subtasks | ÔÇö | Ô£à | ÔÇö |
| Ver Backlog | Ô£à | Ô£à | ÔÇö |
| Actualizar estado de Tasks | ÔÇö | ÔÇö | Ô£à |
| Ver mis Tasks asignadas | ÔÇö | ÔÇö | Ô£à |
| Comentar work items al cerrar | ÔÇö | ÔÇö | Ô£à |
| Ciclo de vida Active (autom├ítico) | ÔÇö | ÔÇö | Ô£à |
| Ciclo de vida Closed (requiere aprobaci├│n usuario) | ÔÇö | ÔÇö | Ô£à |

---

## 5. Configuraci├│n para nuevos desarrolladores

1. Copiar `_pda/_config/custom/.env.example` como `.env` en la ra├¡z del proyecto
2. Completar los valores:
   ```env
   AZURE_DEVOPS_ORG=tu-organizacion
   AZURE_DEVOPS_PROJECT=tu-proyecto
   AZURE_DEVOPS_PROCESS=agile   # o "scrum" seg├║n el tipo de proceso del proyecto
   ```
3. Abrir VS Code y verificar que el servidor MCP est├® corriendo:
   - `Ctrl+Shift+P` ÔåÆ `MCP: List Servers` ÔåÆ el servidor `azure-devops` debe aparecer como activo
4. Si no aparece, recargar VS Code: `Ctrl+Shift+P` ÔåÆ `Developer: Reload Window`
5. Al activar cualquier agente con acceso a Azure DevOps (PM, SM, DEV), el saludo indicar├í el estado de conexi├│n MCP

---

## 6. Archivos creados y modificados

### Archivos nuevos

| Archivo | Descripci├│n |
|---------|-------------|
| `.vscode/mcp.json` | Configuraci├│n del servidor MCP Azure DevOps para VS Code |
| `_pda/_config/custom/scripts/start-azure-devops-mcp.js` | Wrapper que lee `.env` y lanza el servidor MCP |
| `_pda/_config/custom/.env.example` | Plantilla de variables de entorno para el equipo |
| `.gitignore` | Exclusiones de archivos sensibles y generados |

### Archivos modificados

| Archivo | Cambios realizados |
|---------|-------------------|
| `_pda/bmm/agents/pm.md` | A├▒adido: handler action, verificaci├│n MCP en activaci├│n, mapeo de proceso Agile/Scrum, 3 items men├║ (ACE, ACS, AVB), 3 prompts Azure DevOps con tipos/estados din├ímicos |
| `_pda/bmm/agents/sm.md` | A├▒adido: handler action, verificaci├│n MCP en activaci├│n, mapeo de proceso Agile/Scrum, 3 items men├║ (ACS, ACT, AVB), 3 prompts Azure DevOps con tipos/estados din├ímicos |
| `_pda/bmm/agents/dev.md` | A├▒adido: handler action, verificaci├│n MCP en activaci├│n, ciclo de vida con mapeo de proceso Agile/Scrum, aprobaci├│n obligatoria para cierre, reglas con estados din├ímicos, 2 items men├║ (AUT, AMT), 2 prompts Azure DevOps |
| `.github/agents/pda-agent-bmm-pm.agent.md` | Eliminado campo `tools` del frontmatter |
| `.github/agents/pda-agent-bmm-sm.agent.md` | Eliminado campo `tools` del frontmatter |
| `.github/agents/pda-agent-bmm-dev.agent.md` | Eliminado campo `tools` del frontmatter |

### Historial de commits

```
13eed3d (HEAD) Modifico Agente PO
1c55a48 Agrego MCP Server Azure Devops
5c0b533 First commit
```
