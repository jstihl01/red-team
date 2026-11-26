# Plantilla del informe final (INFORME.md)

Reglas de redacción:
- Escrito para gente con prisa: lo importante arriba y en lenguaje llano. Los detalles técnicos van en los hallazgos.
- Sin anestesia y sin teatro: directo, preciso y profesional.
- Todo hallazgo del informe ha pasado por el juez, y por el supervisor si lo hubo.
- Nunca omitas los huecos. Un informe que oculta lo que no revisó engaña a quien lo lee.
- Omite las secciones de hallazgos que queden vacías.

---

```markdown
# Informe red team · <nombre del objetivo>

| | |
|---|---|
| Fecha | <AAAA-MM-DD HH:MM> |
| Objetivo | <rutas> · <commit, o «con cambios sin confirmar»> |
| Modo | <rápido / normal / exhaustivo> |
| Contexto | <propósito del artefacto y lo que pidió el usuario> |

## Veredicto: <NO APTO | APTO CON RESERVAS | APTO>
<Una o dos frases sin anestesia que lo justifiquen.>

**Confianza de la revisión:** <Alta | Media | Baja>. <Por qué, en una línea: cobertura, huecos, calidad de la verificación.>

## En 30 segundos
- <De 3 a 5 viñetas: lo más grave y lo que significa, para quien no va a leer nada más.>

## Frente a la versión anterior (solo en modo nueva versión)
| | <fecha anterior> (<versión>) | <fecha nueva> (<versión>) |
|---|---|---|
| Veredicto | | |
| Críticos · Altos | | |
| Medios | | |
| Bajos · Notas | | |
| Problemas anteriores | — | <resueltos> · <parciales> · <sin resolver> |

<Una o dos frases: si mejora, en qué y qué queda pendiente.>

## Cifras
| Crítica | Alta | Media | Baja | Nota | Descartados por los jueces |
|---|---|---|---|---|---|
| n | n | n | n | n | n |

## Arreglar primero
| # | ID | Problema | Por qué importa | Esfuerzo |
|---|---|---|---|---|
| 1 | | | | S / M / L |

(Los 5 más importantes, ordenados por severidad y, a igual severidad, por menor esfuerzo.)

## Hallazgos

### Críticos
### Altos
### Medios
### Bajos
### Notas

(Cada hallazgo con el formato completo de formato-hallazgo.md.)

## Estado de hallazgos anteriores (verificado)
<Solo en modo nueva versión. La inserta el script de ensamblado: no la escribas a mano.>

## Qué resistió el ataque
<Como mucho 3 líneas. Solo lo que ayuda a no perder tiempo revisándolo otra vez.>

## Cobertura y límites
- **Revisado:** <áreas y lentes>
- **No revisado, y por qué:** <exclusiones del plan>
- **Huecos:** <lentes o áreas que no se completaron, qué pasó en una línea neutra y vía recomendada para cubrirlas>
- **Escáneres:** <cuáles se ejecutaron y qué dieron; o cuáles no estaban disponibles y cuáles se recomiendan>
- **Supuestos:** <lo que se dio por hecho>

## Descartados por los jueces
| ID | Título | Motivo |
|---|---|---|

(Por transparencia: el equipo puede rebatirlos.)

## Próximos pasos
- <Acciones concretas, en orden.>
- <Cómo cubrir los huecos.>
- Volver a pasar el red team tras los arreglos para confirmar que se cerraron.

## Cómo se hizo esta revisión
<Fases ejecutadas, número de agentes por fase, hallazgos brutos frente a confirmados e incidencias.>
```
