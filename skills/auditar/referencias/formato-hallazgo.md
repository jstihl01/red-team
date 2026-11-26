# Formato de hallazgo, escalas y estructura del fichero de salida

Este es el contrato común de todo el red team. Críticos, seguridad, juez, supervisor y director lo usan igual.

## Estructura del fichero de salida (críticos y seguridad)

```
# <Lente> · <alcance>
Encargo: <ID> · Modo: <modo> · Agente: <critico | seguridad>

## Resumen
Una o dos frases con lo peor que has encontrado.
Recuento: Crítica n · Alta n · Media n · Baja n · Nota n

## Hallazgos
(de más a menos grave, con el formato de abajo)

## Huecos de cobertura
- <área o fichero> · <motivo en una línea neutra> · <vía recomendada>
(«Ninguno» si no hay)

## Qué resistió
Como mucho 3 líneas, y solo si ayudan a no perder tiempo revisándolo otra vez. («—» si nada)

<!-- RT-FIN -->
```

La marca `<!-- RT-FIN -->` va siempre en la última línea y solo cuando el fichero está completo. Si falta, el director entiende que el trabajo quedó a medias.

**Escribe por tandas.** Crea el fichero con el esqueleto en cuanto empieces. Ve añadiendo hallazgos (por ejemplo, cada 2 o 3) justo antes del encabezado «## Huecos de cobertura». Al final, completa el resumen, los huecos y la marca de cierre. Así, si te interrumpen, lo hecho no se pierde.

## Formato de cada hallazgo

```
### <PREFIJO>-<NN> · <Título concreto, que se entienda solo>
- **Severidad:** Crítica | Alta | Media | Baja | Nota
- **Confianza:** Confirmado | Probable | Sospecha
- **Ubicación:** `ruta/fichero.ext:120-134` (en documentos: sección, página o párrafo)
- **Evidencia:**
  > cita literal y breve del artefacto (unas 6 líneas como mucho)
- **Qué falla:** por qué está mal, dicho sin rodeos.
- **Impacto:** qué pasa en la práctica: a quién afecta, cuándo y cuánto.
- **Arreglo:** acción concreta, con el fragmento corregido si ayuda. **Esfuerzo:** S | M | L
```

Reglas:
- **Sin evidencia no hay hallazgo.** Si no puedes citar el artefacto, no lo reportes, o déjalo como Sospecha diciendo qué falta comprobar.
- En las citas, sustituye credenciales y datos personales por `[redactado]` y conserva la ubicación.
- **Una causa raíz, un hallazgo.** Si el problema se repite en varios sitios, pon todas las ubicaciones en el mismo hallazgo.
- **Títulos que se entiendan solos.** «La validación del importe acepta negativos», no «Problema en la validación».
- **Arreglos útiles.** Mejor un fragmento corregido que una recomendación abstracta. Esfuerzo: S = horas, M = días, L = semanas.

## Escala de severidad

Mide consecuencias, no gustos.

- **Crítica**: daño grave y probable sin apenas condiciones. Ejemplos: pérdida o exposición de datos, caída total, incumplimiento legal serio o, en un documento, una conclusión o cifra central falsa. Bloquea la entrega.
- **Alta**: problema serio en el uso normal, o con una condición realista. Hay que arreglarlo antes de entregar.
- **Media**: problema real en condiciones concretas, o deuda que encarece claramente el futuro. Hay que arreglarlo pronto.
- **Baja**: impacto limitado o poco probable. Se arregla cuando convenga.
- **Nota**: mejora u observación sin impacto directo.

Reglas:
- Si dudas entre dos niveles, elige el menor. Un falso «Crítico» destruye la credibilidad de todo el informe.
- La severidad no mide lo seguro que estás. Para eso está la confianza.
- No infles para que te hagan caso: el juez lo va a corregir y te restará credibilidad.

## Escala de confianza

- **Confirmado**: lo has comprobado en el propio artefacto. El camino está trazado y la cita es inequívoca.
- **Probable**: hay indicios sólidos, pero depende de algo que no se ve (configuración en ejecución, sistema externo, intención del autor). Di qué falta comprobar.
- **Sospecha**: merece mirarse, pero la evidencia es insuficiente. Úsala poco.

## Identificadores

El plan fija los prefijos (ver `lentes.md`). La numeración usa al menos dos cifras: `COR-01`, `COR-02`… Si una lente se reparte, el plan asigna rangos de IDs disjuntos. El juez conserva los IDs originales. Los hallazgos nuevos del supervisor usan `SUP-01`, `SUP-02`…

## Revisión de una versión nueva

Cuando la ficha trae una versión anterior, los IDs de la revisión nueva llevan una «N»: `COR-N01`, `SEG-N01`, `SUP-N01`… Los IDs sin «N» son siempre del informe anterior. Además, cada crítico añade, antes de «## Huecos de cobertura»:

```
## Estado de hallazgos anteriores
| ID anterior | Estado | Evidencia (ruta:línea) | Comentario |
|---|---|---|---|
```

Estados:
- **Resuelto:** el código lo corrige y, si hay un test que lo respalda, ese test falla cuando se rompe la corrección.
- **Parcial:** corregido solo en parte, o el test citado como evidencia no demuestra la corrección (falso verde), o el síntoma original persiste.
- **Sin resolver:** sigue igual.
- **Ya no aplica:** el código afectado ha desaparecido.

Un hallazgo anterior sin resolver no se repite como hallazgo nuevo: va solo en esta tabla, salvo que empeore o cambie de forma. Un arreglo que introduce un problema nuevo genera un hallazgo nuevo.
