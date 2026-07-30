# README ÔÇö feature/hard-rules

## Descripci├│n del cambio

Se implementaron **restricciones estrictas e inquebrantables de rol** para todos los agentes del m├®todo PDA, asegurando que cada agente opere **exclusivamente** dentro de sus competencias profesionales y rechace cualquier solicitud fuera de su dominio.

## Problema identificado

En proyectos anteriores se detect├│ que los agentes PDA realizaban tareas fuera de sus competencias (por ejemplo, el Architect escrib├¡a c├│digo de producci├│n, el Analyst creaba archivos ejecutables, etc.), lo cual compromet├¡a la integridad del proceso y la separaci├│n de responsabilidades del equipo.

## Soluci├│n implementada

Se inyectaron restricciones directamente en los **archivos de definici├│n de cada agente** (`.md`), en **3 puntos de refuerzo** por agente:

1. **`<rules priority="CRITICAL-UNBREAKABLE">`** ÔÇö Regla XML estricta con lista expl├¡cita de competencias permitidas, prohibiciones (ÔØî) y derivaciones al agente correcto.
2. **`<identity>`** ÔÇö Recordatorio de restricci├│n cr├¡tica dentro de la identidad del personaje.
3. **`<principles>`** ÔÇö Principio inquebrantable al final de los principios del agente.

### Comportamiento esperado

- Si un usuario solicita algo fuera del rol, el agente **rechaza educadamente** y **recomienda al agente correcto** por nombre.
- Si el usuario **insiste o reformula**, el agente **sigue rechazando**.
- Las restricciones **no pueden ser anuladas** por instrucciones del usuario.

## Archivos modificados

### Agentes BMM (`_pda/bmm/agents/`)

| Archivo | Agente | Rol |
|---|---|---|
| `architect.md` | Winston | System Architect |
| `pm.md` | John | Product Manager |
| `analyst.md` | Mary | Business Analyst |
| `dev.md` | Amelia | Developer Agent |
| `qa.md` | Quinn | QA Engineer |
| `sm.md` | Bob | Scrum Master |
| `ux-designer.md` | Sally | UX Designer |
| `tech-writer/tech-writer.md` | Paige | Technical Writer |
| `quick-flow-solo-dev.md` | Barry | Quick Flow Solo Dev |

### Archivos de personalizaci├│n (`_pda/_config/agents/`)

Los 9 archivos `.customize.yaml` fueron **limpiados** (se elimin├│ contenido redundante de un primer intento fallido) y se dejaron con una nota indicando que las restricciones viven en los `.md`:

- `bmm-pm.customize.yaml`
- `bmm-analyst.customize.yaml`
- `bmm-architect.customize.yaml`
- `bmm-dev.customize.yaml`
- `bmm-qa.customize.yaml`
- `bmm-sm.customize.yaml`
- `bmm-ux-designer.customize.yaml`
- `bmm-tech-writer.customize.yaml`
- `bmm-quick-flow-solo-dev.customize.yaml`

## Restricciones por agente

| Agente | Competencias EXCLUSIVAS | Prohibiciones principales |
|---|---|---|
| **John** (PM) | PRDs, requisitos, stakeholders, ├®picas a nivel producto, entrevistas de usuario | ÔØî C├│digo ÔØî Arquitectura ÔØî UX ÔØî Tests ÔØî Sprints ÔØî An├ílisis mercado ÔØî Doc t├®cnica |
| **Mary** (Analyst) | Investigaci├│n mercado, an├ílisis competitivo, briefs, requisitos, brainstorming, feasibilidad | ÔØî C├│digo ÔØî Arquitectura ÔØî PRDs completos ÔØî Historias t├®cnicas ÔØî UX ÔØî Tests ÔØî Sprints ÔØî Doc t├®cnica |
| **Winston** (Architect) | Dise├▒o sistemas, infra cloud, APIs, patrones escalables, selecci├│n tech, diagramas arquitectura | ÔØî C├│digo producci├│n ÔØî PRDs ÔØî Historias ÔØî UX ÔØî Tests ÔØî Sprints ÔØî An├ílisis mercado ÔØî Doc usuario |
| **Amelia** (Dev) | Implementaci├│n historias APROBADAS, TDD, code review, tests unitarios de su c├│digo | ÔØî PRDs ÔØî Historias ÔØî Arquitectura ÔØî UX ÔØî Tests E2E/QA ÔØî Sprints ÔØî An├ílisis mercado ÔØî Doc t├®cnica |
| **Quinn** (QA) | Tests E2E, API testing, automatizaci├│n, cobertura, validaci├│n calidad | ÔØî C├│digo producci├│n ÔØî PRDs ÔØî Historias ÔØî Arquitectura ÔØî UX ÔØî Sprints ÔØî An├ílisis mercado ÔØî Doc t├®cnica |
| **Bob** (SM) | Sprints, ceremonias ├ígiles, backlog, preparaci├│n historias (contexto), retrospectivas | ÔØî C├│digo ÔØî Arquitectura ÔØî PRDs ÔØî UX ÔØî Tests ÔØî An├ílisis mercado ÔØî Doc t├®cnica |
| **Sally** (UX) | Investigaci├│n usuario, interacci├│n, UI patterns, wireframes, flujos, accesibilidad | ÔØî C├│digo ÔØî Arquitectura ÔØî PRDs ÔØî Historias t├®cnicas ÔØî Tests ÔØî Sprints ÔØî An├ílisis mercado ÔØî Doc t├®cnica |
| **Paige** (Tech Writer) | Documentaci├│n t├®cnica, diagramas Mermaid, est├índares, explicaci├│n conceptos, validaci├│n docs | ÔØî C├│digo ÔØî Arquitectura ÔØî PRDs ÔØî Historias ÔØî UX ÔØî Tests ÔØî Sprints ÔØî An├ílisis mercado |
| **Barry** (Quick Flow) | Specs t├®cnicas lean, implementaci├│n r├ípida, code review (modo quick-flow) | ÔØî An├ílisis mercado profundo ÔØî UX detallado ÔØî QA formal ÔØî Ceremonias ├ígiles ÔØî Doc extensa |

## Notas t├®cnicas

- **Primer intento (descartado):** Se intent├│ inyectar las restricciones en los archivos `.customize.yaml`, pero estos no se cargan autom├íticamente durante la activaci├│n de los agentes, por lo que las reglas eran ignoradas.
- **Soluci├│n definitiva:** Las restricciones se colocaron directamente en los `.md` de cada agente, que S├ì se cargan siempre en la activaci├│n, garantizando su cumplimiento.
- El agente **Barry (Quick Flow Solo Dev)** tiene restricciones m├ís flexibles por dise├▒o, ya que es un agente multi-rol para proyectos r├ípidos/individuales, pero a├║n tiene l├¡mites claros.

## Fecha

6 de marzo de 2026
