# Catálogo de lentes

Cada lente es una forma de mirar el artefacto. El cartógrafo elige las lentes según el tipo de artefacto y el modo, y cada crítico trabaja solo con la suya. Puedes añadir lentes propias copiando el formato de las de abajo: prefijo de 3 letras, pregunta central y patrones de fallo.

## Índice

| Prefijo | Lente | Aplica sobre todo a | Agente |
|---|---|---|---|
| COR | Corrección y lógica | Código | critico |
| ARQ | Arquitectura y diseño | Código, diseños técnicos | critico |
| SEG | Seguridad defensiva y protección de datos | Código, configuración, diseños | seguridad |
| FIA | Fiabilidad y manejo de errores | Código | critico |
| REN | Rendimiento y escalabilidad | Código, diseños técnicos | critico |
| TST | Tests y verificabilidad | Código | critico |
| MAN | Mantenibilidad y legibilidad | Código | critico |
| DEP | Dependencias y cadena de suministro | Código | critico |
| OPS | Operación, despliegue y observabilidad | Código, infraestructura | critico |
| DAT | Datos e integridad | Código, modelos de datos | critico |
| API | Contratos e interfaces | Código, especificaciones de API | critico |
| UX | Usabilidad y accesibilidad | Interfaces, documentos para usuarios | critico |
| IA | Funcionalidades con IA y prompts | Código con LLM, prompts, agentes | critico |
| INF | Infraestructura y configuración | IaC, contenedores, CI/CD | critico |
| DOC | Documentación frente a realidad | Repositorios | critico |
| LOG | Lógica y coherencia | Documentos | critico |
| EVI | Evidencias y cifras | Documentos, análisis | critico |
| COM | Completitud y ambigüedad | Requisitos, especificaciones, contratos | critico |
| VIA | Viabilidad | Planes, propuestas, proyectos | critico |
| RIE | Riesgos y supuestos ocultos | Todo | critico |
| STK | Partes interesadas hostiles | Propuestas, estrategias, productos | critico |
| LEG | Cumplimiento y aspectos legales | Lo que trate datos, contratos o regulación | critico |
| CLA | Claridad y estructura | Documentos | critico |
| MET | Metodología y validez | Análisis de datos, estudios, modelos | critico |
| PRE | Pre-mortem | Todo | critico |
| ALT | Abogado del diablo | Todo | critico |

## Selección por defecto

| Tipo de artefacto | rápido (3) | normal (5 a 7) | exhaustivo |
|---|---|---|---|
| Código o repositorio | COR, SEG, ARQ | COR, ARQ, SEG, FIA, TST + 1 o 2 según contexto (REN, DEP, OPS, DAT, API, IA, UX) | Todas las aplicables + PRE |
| Documento (propuesta, plan, estrategia) | LOG, EVI, RIE | LOG, EVI, COM, VIA, RIE, STK (+ LEG) | Todas las de documento + PRE + ALT |
| Especificación o requisitos | COM, LOG, RIE | COM, LOG, VIA, RIE, STK + API o SEG si aplica | Todas las aplicables + PRE |
| Configuración o infraestructura | INF, SEG, OPS | INF, SEG, OPS, FIA, REN | Todas las aplicables + PRE |
| Prompts o agentes de IA | IA, SEG, COM | IA, SEG, COM, FIA, EVI | Todas las aplicables + PRE |
| Análisis de datos | MET, EVI, LOG | MET, EVI, LOG, DAT, CLA, RIE | Todas las aplicables + ALT |

Ajusta la selección al contexto del usuario y a las zonas críticas. Si el usuario pidió un enfoque concreto, ese enfoque manda.

---

## COR · Corrección y lógica
**Pregunta central:** ¿hace lo que dice que hace, en todos los casos?
- Casos límite: vacío, nulo, cero, negativos, máximos, duplicados, Unicode, zonas horarias, años bisiestos, redondeo de dinero.
- Condiciones invertidas, comparaciones erróneas, errores de uno (off-by-one).
- Estados imposibles que el código permite; transiciones no contempladas.
- Concurrencia: condiciones de carrera, comprobar y luego usar, operaciones no atómicas, doble envío.
- Supuestos implícitos sobre el formato, el orden o la unicidad de los datos.
- Código que funciona por casualidad: depende del orden de ejecución, de un valor por defecto o de una única configuración.
- Nombres o comentarios que no coinciden con lo que el código hace de verdad.

## ARQ · Arquitectura y diseño
**Pregunta central:** ¿aguantará el próximo año de cambios, carga y gente nueva?
- Acoplamiento excesivo, dependencias circulares, capas que se saltan.
- Responsabilidades mezcladas: lógica de negocio en controladores o en la interfaz, SQL repartido por todas partes.
- Abstracciones equivocadas: prematuras, que dejan escapar detalles internos o que nadie usa.
- Puntos únicos de fallo, estado global, diseño que impide escalar.
- Sobreingeniería (complejidad sin necesidad) e infraingeniería (atajos que bloquearán el crecimiento).
- Decisiones irreversibles tomadas sin justificar.
- Incoherencia: el mismo problema resuelto de tres maneras distintas.

## SEG · Seguridad defensiva y protección de datos (agente: seguridad)
**Pregunta central:** ¿qué podría salir mal si alguien con malas intenciones, o un simple error humano, toca esto? ¿Y cómo se corrige?
La lista detallada está en la definición del agente `seguridad`. El formato es defensivo: debilidad, ubicación, riesgo y arreglo, sin material ofensivo.

## FIA · Fiabilidad y manejo de errores
**Pregunta central:** ¿qué pasa cuando algo falla? Porque algo siempre falla.
- Excepciones que se tragan, `catch` genéricos, errores que se registran y se ignoran.
- Llamadas externas sin tiempo de espera, sin reintentos, o con reintentos que duplican efectos (falta de idempotencia).
- Fallos parciales que dejan datos a medias, sin transacción ni compensación.
- Recursos que no se liberan: conexiones, ficheros, bloqueos.
- Degradación: ¿se cae todo si cae una dependencia que no es esencial?
- Errores sin contexto suficiente para diagnosticarlos.
- Arranque y parada: configuración ausente, migraciones a medias, apagado sin vaciar colas.

## REN · Rendimiento y escalabilidad
**Pregunta central:** ¿qué pasa con 10 o 100 veces más datos o usuarios?
- Consultas N+1, consultas sin índice, tablas enteras cargadas en memoria.
- Complejidad cuadrática o peor en las rutas más usadas.
- Trabajo repetido que podría cachearse; cachés sin invalidación o sin límite.
- E/S bloqueante en contextos asíncronos; serializaciones innecesarias.
- Sin paginación; respuestas o ficheros sin límite de tamaño.
- Coste: operaciones caras (APIs de pago, consultas pesadas) que se pueden disparar sin control.

## TST · Tests y verificabilidad
**Pregunta central:** si mañana alguien rompe esto, ¿algún test lo detectaría?
- Rutas críticas sin tests; solo se prueba el camino feliz.
- Tests que no comprueban nada útil, que prueban el mock en vez del código o que pasan siempre.
- Tests frágiles: dependen de la hora, del orden, de la red o de datos compartidos.
- No hay tests de errores, de límites ni de regresión de fallos ya conocidos.
- La integración continua no ejecuta los tests, o los ignora cuando fallan.
- Código difícil de probar por diseño: dependencias ocultas, efectos secundarios.

## MAN · Mantenibilidad y legibilidad
**Pregunta central:** ¿cuánto le cuesta a alguien nuevo cambiar esto sin romper nada?
- Funciones o ficheros enormes, anidamiento profundo, complejidad alta.
- Lógica duplicada: copiar y pegar con pequeñas variaciones.
- Nombres engañosos o genéricos; números y cadenas mágicas.
- Código muerto, comentado o escondido tras flags olvidados.
- Estilos y patrones inconsistentes; ausencia de convenciones.
- Comentarios que mienten, o que explican el qué en vez del porqué.

## DEP · Dependencias y cadena de suministro
**Pregunta central:** ¿de qué código ajeno depende esto y cuánto riesgo trae?
- Dependencias sin versión fijada, sin fichero de bloqueo o con rangos amplios.
- Paquetes abandonados, con un solo mantenedor o con nombres sospechosamente parecidos a otros populares.
- Dependencias pesadas para tareas triviales, o duplicadas en varias versiones.
- Licencias incompatibles con el uso previsto.
- Versiones con vulnerabilidades conocidas. Apóyate en los resultados de escáneres si los hay.
- Scripts de instalación o pasos de CI que descargan y ejecutan código sin verificarlo.

## OPS · Operación, despliegue y observabilidad
**Pregunta central:** ¿se puede desplegar, vigilar y recuperar esto a las 3 de la mañana?
- Configuración de cada entorno mezclada con el código; secretos fuera de un gestor de secretos.
- Despliegues sin vuelta atrás; migraciones de base de datos que no son reversibles ni compatibles con la versión anterior.
- Logs insuficientes, sin forma de correlacionarlos, o tan abundantes que salen caros.
- Sin métricas ni alertas sobre lo que importa: errores, latencia, colas.
- Sin comprobaciones de salud; dependencia de pasos manuales no documentados.
- Copias de seguridad y recuperación sin definir o sin probar.

## DAT · Datos e integridad
**Pregunta central:** ¿se pueden corromper, perder o contradecir los datos?
- Restricciones que deberían estar en la base de datos y solo están en el código (o en ningún sitio).
- Tipos inadecuados: dinero en coma flotante, fechas guardadas como texto.
- Migraciones que pierden información; borrados en cascada peligrosos.
- Varias fuentes de verdad para el mismo dato, que acaban divergiendo.
- Datos personales innecesarios, sin política de retención o sin forma de borrarlos (RGPD).
- Importaciones y exportaciones sin validación ni control de codificación.

## API · Contratos e interfaces
**Pregunta central:** ¿quien consume esto puede fiarse de lo que promete?
- Cambios incompatibles sin versionado; contratos implícitos.
- Validación de entrada ausente o distinta según el endpoint.
- Errores con formatos distintos, códigos HTTP incorrectos, mensajes inútiles.
- Documentación (OpenAPI, README) que no coincide con el comportamiento real.
- Paginación, filtros y orden inconsistentes; respuestas sin límite.
- Operaciones que se reintentan sin garantía de idempotencia.

## UX · Usabilidad y accesibilidad
**Pregunta central:** ¿una persona real, con prisa y sin manual, consigue lo que quiere?
- Flujos confusos, pasos innecesarios, acciones destructivas sin confirmación ni forma de deshacer.
- Mensajes de error que culpan al usuario o no le dicen cómo seguir.
- Accesibilidad (WCAG): contraste, navegación con teclado, textos alternativos, etiquetas en formularios.
- Estados vacíos, de carga y de error sin diseñar.
- Internacionalización: textos incrustados en el código, formatos de fecha y moneda.

## IA · Funcionalidades con IA y prompts
**Pregunta central:** ¿qué pasa cuando el modelo se equivoca, o cuando alguien intenta que se equivoque?
- Instrucciones ambiguas o contradictorias en los prompts; dependencia de una redacción frágil.
- Inyección de instrucciones: contenido externo (documentos, webs, correos) que llega al modelo sin aislar.
- Herramientas con más permisos de los necesarios; acciones irreversibles sin confirmación humana.
- Salida del modelo usada sin validar: como código, SQL, HTML o decisión automática.
- Sin evaluación: no hay forma de saber si un cambio de prompt o de modelo empeora los resultados.
- Costes y latencias sin control; no se gestionan los rechazos ni los errores del modelo.

## INF · Infraestructura y configuración
**Pregunta central:** ¿la configuración protege y sostiene el sistema, o lo deja expuesto?
- Privilegios excesivos: IAM, contenedores que corren como root, cuentas de servicio comodín.
- Puertos, buckets o paneles expuestos; cifrado desactivado.
- Sin límites de recursos, sin redundancia, todo en una única zona.
- Diferencias entre entornos; valores fijos que deberían ser variables.
- Pipelines de CI/CD que dejan los secretos al alcance de ramas no fiables.

## DOC · Documentación frente a realidad
**Pregunta central:** si alguien sigue la documentación al pie de la letra, ¿funciona?
- Instrucciones de instalación o de uso desactualizadas.
- Comportamientos documentados que el código no implementa, y al revés.
- Decisiones importantes sin documentar; sin guía de contribución ni de operación.

## LOG · Lógica y coherencia
**Pregunta central:** ¿se sostiene el razonamiento de principio a fin?
- Contradicciones entre secciones, entre el texto y las tablas, o entre el resumen y el desarrollo.
- Conclusiones que no se derivan de lo expuesto; saltos lógicos; razonamientos circulares.
- Falsas dicotomías, generalizaciones a partir de un solo caso, correlación tomada por causalidad.
- Términos usados con significados distintos según la sección.

## EVI · Evidencias y cifras
**Pregunta central:** ¿cada afirmación importante está respaldada, y cuadran las cuentas?
- Recalcula: sumas, porcentajes, totales, conversiones y proyecciones.
- Afirmaciones sin fuente, o con fuentes débiles, antiguas o sesgadas.
- Datos escogidos a conveniencia; comparaciones con bases distintas.
- Precisión falsa: cifras con decimales sobre estimaciones vagas.

## COM · Completitud y ambigüedad
**Pregunta central:** ¿podrían dos personas leer esto y construir dos cosas distintas?
- Requisitos ambiguos («rápido», «seguro», «intuitivo») sin un criterio medible.
- Casos, actores o escenarios no contemplados; faltan requisitos no funcionales.
- «Por definir», TBD, dependencias sin responsable.
- Criterios de aceptación inexistentes o que no se pueden verificar.

## VIA · Viabilidad
**Pregunta central:** ¿se puede hacer de verdad con este tiempo, este dinero y este equipo?
- Plazos sin margen; tareas críticas encadenadas en serie; dependencias externas sin plan B.
- Presupuestos incompletos, con costes ocultos: mantenimiento, licencias, formación, soporte.
- Capacidades del equipo que se dan por hechas sin evidencia.
- Supuestos técnicos sin probar.

## RIE · Riesgos y supuestos ocultos
**Pregunta central:** ¿qué tiene que ser verdad para que esto salga bien, y qué pasa si no lo es?
- Supuestos implícitos sobre usuarios, mercado, proveedores, normativa o tecnología.
- Riesgos sin responsable, sin probabilidad ni impacto, o sin mitigación.
- Dependencia de una sola persona, un solo proveedor o un solo cliente.
- Escenarios de fallo que nadie ha contemplado.

## STK · Partes interesadas hostiles
**Pregunta central:** ¿cómo lo destrozaría cada persona escéptica que lo va a leer?
Adopta por turnos la mirada del cliente que paga, del director financiero, del regulador o auditor, del equipo que tendrá que operarlo, del usuario final, del competidor y del abogado de la otra parte. Para cada uno, anota su objeción más dura y si el artefacto la responde. Cada objeción tiene que apoyarse en algo concreto del artefacto.

## LEG · Cumplimiento y aspectos legales
**Pregunta central:** ¿hay algo aquí que pueda acabar en una sanción, un litigio o una reclamación?
- Protección de datos (RGPD y LOPDGDD): base legal, minimización, retención, transferencias internacionales.
- Accesibilidad obligatoria, propiedad intelectual y licencias, cláusulas contractuales arriesgadas.
- Normativa sectorial aplicable que no se menciona.
Señala el problema y recomienda una revisión profesional. Esto no es asesoramiento jurídico.

## CLA · Claridad y estructura
**Pregunta central:** ¿lo entiende su público a la primera?
- Lo importante enterrado; un resumen que no resume.
- Jerga sin definir, frases interminables, voz pasiva que esconde quién es responsable.
- Una estructura que obliga a saltar de un sitio a otro para entender algo.

## MET · Metodología y validez
**Pregunta central:** ¿resistirían las conclusiones a un revisor experto?
- Muestras pequeñas o sesgadas; sin grupo de control; datos de prueba que se cuelan en el entrenamiento.
- Métricas que no sirven para el objetivo; significación estadística mal interpretada.
- Resultados que no se pueden reproducir: sin semillas, sin versión de los datos, con pasos manuales.

## PRE · Pre-mortem
**Pregunta central:** dentro de 12 meses esto ha fracasado de forma estrepitosa. ¿Por qué?
Escribe las 3 a 5 causas más probables del fracaso. Ancla cada una en algo del artefacto que ya hoy apunta a ese final, e indica la señal temprana que lo anunciaría y qué hacer ya para evitarlo. Formato de hallazgo normal.

## ALT · Abogado del diablo
**Pregunta central:** ¿es este el enfoque correcto, o estamos puliendo la solución equivocada?
- ¿Qué alternativa más simple, barata o probada resolvería el mismo problema?
- ¿Qué decisión de fondo no ha cuestionado nadie?
- ¿Qué pasaría si no se hiciera nada?
Cada objeción tiene que apoyarse en el propio artefacto (requisitos, restricciones, cifras), no en preferencias personales.
