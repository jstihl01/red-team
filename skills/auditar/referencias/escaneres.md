# Escáneres automáticos (opcional)

**Para qué sirven:** las herramientas especializadas detectan mejor las vulnerabilidades conocidas y los secretos, porque lo hacen de forma determinista. El red team usa su salida como evidencia y se centra en lo que aporta valor: triar, priorizar y explicar cómo arreglar.

## Reglas

- Usa solo los escáneres que **ya estén instalados**. No instales nada sin permiso explícito del usuario.
- Comprueba si están disponibles con `<herramienta> --version`. Si una opción falla por la versión instalada, consulta `--help` y ajústala. Si no funciona en un intento razonable, pasa a la siguiente herramienta.
- Guarda cada salida en `<carpeta de la revisión>/escaneres/<herramienta>.json` o `.txt`. Usa la opción de fichero de salida de la herramienta o guarda su salida estándar en ese fichero. Cita únicamente evidencia con los secretos redactados.
- No ejecutes nada del propio proyecto: ni instalaciones, ni builds, ni tests, ni scripts. Estos escáneres solo leen.
- Algunos consultan bases de datos públicas de vulnerabilidades y, para ello, envían la lista de dependencias (nombres y versiones). Es práctica habitual. Pero si el usuario pidió `sin-escaneres`, o el proyecto es confidencial y no está claro si se puede, no los ejecutes y recomiéndalos en el informe.
- Si un escáner tarda más de unos 5 minutos, detenlo y anótalo.

## Herramientas

| Qué detecta | Herramienta | Comando orientativo | ¿Usa la red? |
|---|---|---|---|
| Secretos en ficheros | gitleaks | `gitleaks dir <ruta> --no-banner --redact --report-format json --report-path <salida>` (versiones antiguas: `gitleaks detect --no-git --source <ruta> …`) | No |
| Patrones de código inseguro (SAST) | semgrep | `semgrep scan --config p/default --metrics off --json --output <salida> <ruta>` | Sí, para descargar reglas |
| Dependencias con vulnerabilidades conocidas | osv-scanner | `osv-scanner scan source -r <ruta> --format json --output <salida>` | Sí |
| Dependencias de npm | npm | `npm audit --json --ignore-scripts --prefix <carpeta con package-lock.json>` | Sí |
| Vulnerabilidades, secretos y configuración | trivy | `trivy fs --scanners vuln,secret,misconfig --format json --output <salida> <ruta>` | Sí, para descargar su base de datos |

Si no hay ninguno instalado, no pasa nada. En «Cobertura y límites» del informe, recomienda los que encajen con el proyecto.

## Informes previos

Pasa a la lente de seguridad los informes defensivos previos aportados por el usuario o encontrados en el objetivo. Verifica qué hallazgos siguen presentes en la versión actual y priorízalos junto con los demás.
