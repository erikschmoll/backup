# Plataforma de Desarrollo Agéntico

Framework de desarrollo guiado por IA que integra agentes especializados y flujos de trabajo estructurados directamente en GitHub Copilot. Transforma el proceso de construcción de software — desde la ideación hasta la implementación — en una secuencia reproducible y asistida por LLMs.

---

## Instalación

El paquete está publicado en el feed privado de Azure Artifacts (`SofreDigital/pda-package`). Sigue estos pasos **una sola vez por máquina**:

### 1. Instalar la herramienta de autenticación

```powershell
npm install -g vsts-npm-auth
```

### 2. Apuntar npm al feed privado

```powershell
npm config set registry https://pkgs.dev.azure.com/SofreDigital/_packaging/pda-package/npm/registry/
```

### 3. Autenticarse con Azure DevOps

Ejecuta esto desde **PowerShell** (no CMD):

```powershell
vsts-npm-auth -config "$env:USERPROFILE\.npmrc"
```

Se abrirá el browser para hacer login con tu cuenta de Azure DevOps. Una vez autenticado, el token se guarda automáticamente.

### 4. Crear un nuevo proyecto PDA

**Proyecto nuevo** — crea una carpeta con el nombre indicado:
```powershell
npx create-pda-project mi-proyecto
cd mi-proyecto
# El asistente ofrece configurar los MCP al final. Para hacerlo a mano: cp .env.example .env
```

**Proyecto existente** — instala PDA en el directorio actual:
```powershell
cd mi-proyecto-existente
npx create-pda-project .
# El asistente ofrece configurar los MCP al final. Para hacerlo a mano: cp .env.example .env
```

#### Selección de stack

Al crear el proyecto, un asistente interactivo pregunta por el stack tecnológico en tres capas. Según lo que elijas, los agentes de desarrollo se configuran con las mejores prácticas de esas tecnologías.

| Capa | Opciones |
|------|----------|
| **Frontend** | `react-next` (React / Next.js) · `vue` (Vue) |
| **Backend** | `dotnet` (.NET) · `node-express` (Node / Express) |
| **Base de datos** | `postgresql` · `mongodb` · `sqlserver` |

Para cada capa se elige con las flechas ↑/↓ y se confirma con Enter; `Ninguna / Skip` deja la capa sin configurar.

**Modo no interactivo** (CI o sin preguntas) — pasá el stack por flags y `--yes`:
```powershell
npx create-pda-project mi-proyecto --frontend react-next --backend node-express --database postgresql --yes
```
Cualquier capa sin flag queda sin configurar. Sin terminal interactiva (CI) se entra automáticamente a este modo.

Para instalar in-place sobre archivos existentes, agregá `--force`:
```powershell
npx create-pda-project . --frontend vue --force
```

#### Configuración de MCP

Como último paso (solo en modo interactivo), el asistente ofrece configurar los servidores MCP. Si aceptás, te pregunta integración por integración y, para cada una que confirmes, pide sus variables mostrando un texto de ayuda. Con tus respuestas genera el `.env` del proyecto a partir de `.env.example`.

- Si respondés que no, el proyecto se crea sin `.env` — lo configurás luego a mano con `cp .env.example .env`.
- Nunca sobrescribe un `.env` existente.
- En modo no interactivo (`--yes`, CI o sin terminal) este paso se omite; usá `--skip-mcp` para saltarlo explícitamente.

Abre el workspace en VS Code y escribe **`pda help`** en GitHub Copilot para empezar.

---

## ¿Qué es?

La **Plataforma de Desarrollo Agéntico (PDA)** es un conjunto de skills, agentes y flujos de trabajo para GitHub Copilot que guía a los equipos a través de las fases completas del ciclo de vida del software: análisis, planificación, solución técnica e implementación.

Cada skill es una instrucción especializada que el agente sigue con rigor, produciendo artefactos concretos (PRDs, arquitecturas, historias, tests, código) y encadenándose con el siguiente paso del flujo.

---

## Módulos instalados

| Módulo | Versión | Descripción |
|--------|---------|-------------|
| **Core** | 6.2.2 | Utilidades base: brainstorming, destilador, revisión editorial, ayuda |
| **BMM — PDA Method** | 6.2.2 | Flujo completo de desarrollo: análisis → planificación → solución → implementación |
| **TEA — Test Architecture Enterprise** | 1.7.2 | Framework de arquitectura de pruebas: ATDD, cobertura, CI/CD, NFRs |
| **WDS — Web Design Studio** | 0.3.1 | Diseño UX guiado: brief, escenarios, especificaciones, entrega de diseño |

---

## Flujo de trabajo principal (BMM)

El módulo BMM organiza el desarrollo en cuatro fases secuenciales:

```
1-analysis → 2-planning → 3-solutioning → 4-implementation
```

### Fase 1 — Análisis

| Skill | Código | Descripción |
|-------|--------|-------------|
| `pda-product-brief` | `CB` | Exploración guiada de la idea de producto |
| `pda-brainstorming` | `BP` | Facilitación de sesiones de ideación |
| `pda-domain-research` | `DR` | Investigación del dominio e industria |
| `pda-market-research` | `MR` | Análisis competitivo y de mercado |
| `pda-technical-research` | `TR` | Viabilidad técnica y opciones de arquitectura |
| `pda-document-project` | `DP` | Documentación de proyectos brownfield existentes |

### Fase 2 — Planificación

| Skill | Código | Requerido | Descripción |
|-------|--------|-----------|-------------|
| `pda-create-prd` | `CP` | ✅ | Creación facilitada del Product Requirements Document |
| `pda-validate-prd` | `VP` | — | Validación del PRD contra estándares |
| `pda-edit-prd` | `EP` | — | Edición y mejora del PRD |
| `pda-create-ux-design` | `CU` | — | Planificación del diseño UX |

### Fase 3 — Solución técnica

| Skill | Código | Requerido | Descripción |
|-------|--------|-----------|-------------|
| `pda-create-architecture` | `CA` | ✅ | Documentación de decisiones técnicas |
| `pda-create-epics-and-stories` | `CE` | ✅ | Desglose en épicas e historias de usuario |
| `pda-check-implementation-readiness` | `IR` | ✅ | Verificación de alineación PRD / UX / Arquitectura / Épicas |

### Fase 4 — Implementación

| Skill | Código | Requerido | Descripción |
|-------|--------|-----------|-------------|
| `pda-sprint-planning` | `SP` | ✅ | Plan de sprint para todos los agentes de implementación |
| `pda-create-story` | `CS` | ✅ | Preparación de la siguiente historia del sprint |
| `pda-dev-story` | `DS` | ✅ | Implementación de la historia (código + tests) |
| `pda-code-review` | `CR` | — | Revisión de código antes de cerrar la historia |
| `pda-qa-generate-e2e-tests` | `QA` | — | Generación de tests E2E automatizados |
| `pda-retrospective` | `ER` | — | Revisión al final de una épica |

**Ciclo de historia:** `CS → DS → CR` — si hay observaciones vuelve a `DS`; si la épica termina, ejecuta `ER`.

---

## Skills disponibles en todo momento (Core)

| Skill | Código | Descripción |
|-------|--------|-------------|
| `pda-help` | `BH` | Orientación sobre el estado actual y próximo paso |
| `pda-quick-dev` | `QQ` | Intención → código: flujo unificado de implementación rápida |
| `pda-brainstorming` | `BSP` | Sesión de ideación con técnicas guiadas |
| `pda-distillator` | `DG` | Compresión de documentos optimizada para LLMs |
| `pda-code-review` | `CR` | Revisión adversarial de código |
| `pda-correct-course` | `CC` | Gestión de cambios significativos durante el sprint |
| `pda-agent-tech-writer` | `WD/MG/VD/EC` | Redacción técnica, diagramas Mermaid, validación de docs |
| `pda-party-mode` | `PM` | Discusiones multi-agente (todos los agentes a la vez) |
| `pda-shard-doc` | `SD` | Fragmentación de documentos grandes (+500 líneas) |
| `pda-index-docs` | `ID` | Generación de índices de documentación |

---

## Módulo TEA — Test Architecture Enterprise

Flujo especializado para arquitectura de pruebas de calidad empresarial:

```
Test Design → Test Framework → CI Setup → ATDD → Test Automation → NFR Assessment → Test Review → Traceability
```

| Skill | Código | Descripción |
|-------|--------|-------------|
| `pda-testarch-test-design` | `TD` | Plan de pruebas basado en riesgos |
| `pda-testarch-framework` | `TF` | Inicialización del framework de pruebas |
| `pda-testarch-ci` | `CI` | Configuración del pipeline CI/CD de calidad |
| `pda-testarch-atdd` | `AT` | Generación de tests ATDD (fase rojo del TDD) |
| `pda-testarch-automate` | `TA` | Expansión de cobertura de automatización |
| `pda-testarch-nfr` | `NR` | Evaluación de requerimientos no funcionales |
| `pda-testarch-test-review` | `RV` | Auditoría de calidad (score 0-100) |
| `pda-testarch-trace` | `TR` | Matriz de trazabilidad y gate de calidad |
| `pda-teach-me-testing` | `TMT` | Academia de testing (7 sesiones progresivas) |

---

## Módulo WDS — Web Design Studio

Flujo para proyectos con UI como componente principal:

```
Project Brief → Trigger Mapping → Outline Scenarios → Conceptual Specs → Design System → Design Delivery → Agentic Development
```

| Skill | Código | Descripción |
|-------|--------|-------------|
| `pda-wds-alignment` | `AS` | Alineación con stakeholders y acuerdo de servicio |
| `pda-wds-platform-requirements` | `PR` | Restricciones técnicas: plataformas, dispositivos, integraciones |
| `pda-wds-outline-scenarios` | `OS` | Journeys de usuario como persona + objetivo + resultado |
| `pda-wds-conceptual-specs` | `SP` | Especificación visual detallada por página/componente |
| `pda-wds-design-system` | `DS` | Biblioteca de componentes y design tokens |
| `pda-wds-design-delivery` | `DD` | Empaquetado de diseño para handoff al desarrollador |
| `pda-wds-agentic-development` | `AD` | Ciclo iterativo de build + verificación con browser |

---

## Agentes especializados

Los siguientes agentes pueden activarse para asumir roles expertos en conversaciones:

| Agente | Rol |
|--------|-----|
| **Mary** (`pda-agent-analyst`) | Analista de negocio y experta en requerimientos |
| **John** (`pda-agent-pm`) | Product Manager — PRDs y descubrimiento de producto |
| **Sally** (`pda-agent-ux-designer`) | Diseñadora UX/UI |
| **Winston** (`pda-agent-architect`) | Arquitecto de sistemas y diseño técnico |
| **Diego** (`pda-agent-dba`) | Arquitecto y administrador de bases de datos |
| **Amelia** (`pda-agent-dev`) | Ingeniera de software senior — implementación de historias |
| **Quinn** (`pda-agent-qa`) | Ingeniero QA — automatización y cobertura |
| **Bob** (`pda-agent-sm`) | Scrum Master — planificación y preparación de sprints |
| **Petra** (`pda-agent-ppm`) | Portfolio Project Manager — supervisión multi-proyecto |
| **Barry** (`pda-agent-quick-flow-solo-dev`) | Developer fullstack para flujos rápidos |
| **Paige** (`pda-agent-tech-writer`) | Especialista en documentación técnica |
| **Murat** (`pda-tea`) | Arquitecto de pruebas y asesor de calidad |
| **Freya** (`wds-agent-freya-ux`) | Diseñadora UX estratégica para WDS |
| **Saga** (`wds-agent-saga-analyst`) | Analista de producto para WDS |

---

## Estructura de artefactos

```
_pda-output/
  planning-artifacts/     # PRDs, arquitectura, épicas, diseño UX
  implementation-artifacts/  # Sprint plan, historias, tests, retrospectivas
docs/                       # Conocimiento del proyecto (project_knowledge)
```

---

## Servidores MCP integrados

La plataforma incluye servidores MCP (Model Context Protocol) preconfigurados en [.vscode/mcp.json](.vscode/mcp.json) que amplían las capacidades de los agentes con acceso a herramientas externas en tiempo real.

| Servidor | Propósito | Variables requeridas |
|----------|-----------|----------------------|
| **azure-devops** | Gestión de work items, épicas, historias, boards y pipelines en Azure DevOps (~80 herramientas). Usado por John (PM), Bob (SM) y Amelia (DEV). | `AZURE_DEVOPS_ORG`, `AZURE_DEVOPS_PROJECT`, `AZURE_DEVOPS_PROCESS` |
| **figma-design** | Diseño de interfaces directamente en Figma desde VS Code. Usado por Sally (UX Designer). | `CHANNEL` (Channel ID del plugin MCP Bridge en Figma Desktop) |
| **shadcn** | Acceso a componentes y documentación de shadcn/ui. | — |
| **mui-mcp** | Acceso a componentes y documentación de Material UI. | — |
| **postgres** | Consultas y operaciones en PostgreSQL. | `POSTGRES_CONNECTION_STRING` |
| **mongodb** | Consultas y operaciones en MongoDB. | `MONGODB_CONNECTION_STRING` |
| **teradata** | Consultas y operaciones en Teradata. | `TERADATA_DATABASE_URI` |

### Configuración inicial

1. Copia el archivo de variables de entorno (omitilo si el wizard de creación ya generó el `.env`):
   ```bash
   cp .env.example .env
   ```
2. Completa en `.env` solo los servidores que vayas a usar — los demás se inician sin error aunque estén vacíos.
3. VS Code detecta automáticamente los servidores al abrir el workspace.

> **Figma:** requiere Figma Desktop instalado con el plugin **MCP Bridge** activo (Dev Mode → Plugins → MCP Bridge) para obtener el `CHANNEL`.
>
> **Azure DevOps:** usa autenticación interactiva vía browser (Azure AD) — no requiere PAT.

---

## Configuración

| Parámetro | Valor |
|-----------|-------|
| `project_name` | *(no configurado)* |
| `communication_language` | Spanish |
| `document_output_language` | Spanish |
| `user_skill_level` | intermediate |
| IDE integrado | GitHub Copilot |

---

## Cómo empezar

1. **¿No sabes por dónde empezar?** Escribe `pda help` en GitHub Copilot — el skill `pda-help` analiza el estado actual y te dice el próximo paso recomendado.

2. **Proyecto nuevo:** Sigue el flujo BMM en orden: Brief → PRD → Arquitectura → Épicas → Sprint → Historias.

3. **Proyecto existente (brownfield):** Empieza con `pda-document-project` (`DP`) o `pda-generate-project-context` (`GPC`) para dar contexto al agente antes de cualquier otro flujo.

4. **Solo quiero implementar algo rápido:** Usa `pda-quick-dev` (`QQ`) — flujo unificado intención → código sin pasar por todo el proceso.

> **Recomendación:** Cada skill debe ejecutarse en una ventana de contexto nueva para mejores resultados.
