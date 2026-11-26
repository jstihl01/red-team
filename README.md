# Red Team para Codex

Red Team revisa código, repositorios y documentos desde varias perspectivas. Cada crítico trabaja con una lente. El juez contrasta las evidencias y el supervisor comprueba los descartes y la cobertura. El informe prioriza los problemas que se sostienen y propone arreglos.

## Instalación

Desde GitHub, registra el repositorio como marketplace e instala el plugin:

```powershell
codex plugin marketplace add jstihl01/red-team --ref main
codex plugin add red-team@red-team-local
```

Con una copia local, ejecuta estos comandos desde la raíz de este directorio:

```powershell
codex plugin marketplace add .
codex plugin add red-team@red-team-local
```

En la aplicación de Codex también puedes instalar **Red Team** desde el marketplace **Red Team Local**. Abre un chat nuevo en el proyecto que quieras revisar y selecciona `red-team:auditar` con el selector de habilidades.

Consulta la [documentación de marketplaces y plugins de Codex](https://developers.openai.com/plugins/build/plugins).

## Uso

```text
$red-team:auditar <objetivo> [rapido|normal|exhaustivo] [sin-escaneres] [nueva-version] [contexto o enfoque]
```

| Petición | Resultado |
|---|---|
| `$red-team:auditar README.md rapido sin-escaneres` | Pasada rápida sobre un documento local |
| `$red-team:auditar src/ usa subagentes y céntrate en la lógica de pagos` | Auditoría normal de una carpeta con un enfoque concreto |
| `$red-team:auditar "docs/oferta final.md" exhaustivo` | Revisión a fondo de una ruta con espacios |
| `$red-team:auditar https://github.com/org/repo` | Clona un repositorio para revisarlo mediante lectura estática |
| `$red-team:auditar "C:\descargas\app.zip" nueva-version` | Contrasta el archivo con la última revisión del mismo objetivo |

También puedes pedirlo con tus palabras. Indicar el propósito, el público y tus preocupaciones ayuda a seleccionar las lentes y calibrar los hallazgos.

| Modo | Lentes | Supervisión |
|---|---|---|
| `rapido` | Hasta 3, las de mayor riesgo | El director aplica las reglas de veredicto |
| `normal` | 5 a 7 aplicables | Supervisor |
| `exhaustivo` | Hasta 12, divisibles por componente | Supervisor |

Codex puede repartir los encargos entre subagentes de la sesión. La habilidad les entrega un rol y un alcance concretos. Si la sesión trabaja en serie, completa las mismas fases y explica en el informe el efecto sobre la independencia. Un plan con más de 12 subagentes se confirma antes de lanzarlo.

### Qué se revisa

El [catálogo de lentes](skills/auditar/referencias/lentes.md) cubre corrección, arquitectura, seguridad defensiva, fiabilidad, rendimiento, pruebas y operación, además de lógica, cifras, viabilidad, riesgos y claridad de documentos. Los hallazgos se apoyan en ubicaciones y citas, y el juez revisa su severidad, su confianza y el arreglo propuesto.

El objetivo se lee de forma estática. Si están disponibles, los [escáneres defensivos](skills/auditar/referencias/escaneres.md) aportan evidencia adicional. Usa `sin-escaneres` para omitirlos. Git y `tar` se usan para resolver repositorios remotos y archivos comprimidos. La habilidad puede usar PowerShell 7 o Windows PowerShell para calcular hashes, comparar versiones y ensamblar el informe.

### Nueva versión

Con `nueva-version`, el plugin busca una revisión previa y compara el contenido de ambas versiones. Si coincide, enlaza el informe anterior. Si hay cambios, registra las diferencias en `00-diferencias.md`, revisa el objetivo y contrasta el estado de cada hallazgo anterior. Los nuevos llevan una N en el identificador, como `COR-N01`.

## Informe

```text
informes-red-team/<objetivo>-<fecha>/
├── INFORME.md
├── objetivo.txt
├── 00-plan.md
├── 00-diferencias.md     # Si se comparó con una versión anterior
├── hallazgos/
├── huecos.md
├── 10-juez.md
├── 20-supervisor.md    # En modo normal o exhaustivo
└── escaneres/          # Si se ejecutaron
```

Empieza por `INFORME.md`. Incluye el veredicto, la confianza, los arreglos prioritarios y los hallazgos verificados con su evidencia. También recoge las áreas que quedaron fuera y los descartes del juez. Un hueco en un área crítica limita el veredicto a **APTO CON RESERVAS** o **NO APTO**.

## Personalización

| Qué cambiar | Archivo |
|---|---|
| Flujo y modos | [SKILL.md](skills/auditar/SKILL.md) |
| Lentes | [lentes.md](skills/auditar/referencias/lentes.md) |
| Instrucciones del equipo | [roles](skills/auditar/referencias/roles/) |
| Severidades y evidencias | [formato-hallazgo.md](skills/auditar/referencias/formato-hallazgo.md) |
| Informe y huecos | [plantilla-informe.md](skills/auditar/referencias/plantilla-informe.md) y [protocolo-bloqueos.md](skills/auditar/referencias/protocolo-bloqueos.md) |

El manifiesto está en [plugin.json](plugin.json) y el catálogo local en [marketplace.json](.agents/plugins/marketplace.json). La habilidad carga sus roles, referencias y scripts desde su propio directorio.
