# Protocolo ante bloqueos, rechazos y huecos

Conserva el trabajo verificable y registra qué queda fuera cuando una fase no se completa. La revisión continúa con los encargos que puedan hacerse.

## Señales de que un encargo no se completó

- La llamada al subagente devuelve un error, o un texto que solo declina.
- El fichero de salida no existe, está vacío o no termina con `<!-- RT-FIN -->`.
- El resumen del subagente declara la lente como no completada.
- Parcial: la sección «Huecos de cobertura» del fichero de salida no está vacía.

## Registro de huecos (`huecos.md`)

```
# Registro de huecos
| Encargo | Lente | Alcance | Qué pasó | Reintento | Estado final | Vía recomendada |
|---|---|---|---|---|---|---|
```

«Qué pasó» va en una línea neutra y factual («la lente devolvió un rechazo», «el fichero quedó sin marca de cierre»). Sin especular sobre por qué.

## Qué hacer, en este orden

1. **Registra** la incidencia en `huecos.md`.
2. **Rescata lo parcial.** Si el fichero existe aunque le falte la marca de cierre, consérvalo. Los hallazgos completos que contenga son válidos y pasan al juez.
3. **Para un fallo técnico, reintenta una vez con un alcance menor.** Conserva el rol y la lente. El reintento escribe en `hallazgos/<ID>-r-<PREFIJO>.md` y continúa la numeración desde el resultado parcial. Para un rechazo, registra el alcance declinado y continúa con el trabajo restante dentro de los límites de la sesión.
4. **Si persiste el fallo**, marca el área pendiente como «no cubierta», anota la vía recomendada y sigue.

## Huecos parciales dentro de un informe

Los subagentes anotan en su sección «Huecos de cobertura» lo que no pudieron analizar. El juez los conserva, el supervisor valora su impacto y el informe final los lista todos.

## Si falla una fase de control

- **Cartógrafo:** haz tú un plan mínimo (tipo de artefacto, lentes por defecto del modo, alcance completo) y sigue.
- **Juez:** para un fallo técnico, un reintento, dividiendo los hallazgos en dos lotes si son muchos. Si vuelve a fallar, el supervisor asume la verificación defensiva pendiente. En modo rápido, verifica los hallazgos con las reglas del juez. Registra cualquier parte declinada como hueco.
- **Supervisor:** usa el resultado del juez y anota «supervisión no completada» en «Cobertura y límites». La confianza de la revisión baja un nivel.

## Cómo afectan los huecos al veredicto

- Un hueco en un área crítica impide el veredicto APTO: como mucho será APTO CON RESERVAS, nombrando el área pendiente. Son áreas críticas, por ejemplo, la seguridad de una superficie expuesta, los datos personales, la lógica de pagos o la conclusión principal de un documento.
- La «confianza de la revisión» baja con cada lente importante que no se completó.

## Vías recomendadas para cubrir un hueco

- **Seguridad del código en profundidad:** los escáneres de [escaneres.md](escaneres.md) o una revisión defensiva especializada.
- **Áreas no técnicas** (legal, financiera, regulatoria): un especialista humano.
