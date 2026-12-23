# Evaluación técnica de Concord MCP

**David García García | Ingeniería en Sistemas Computacionales | 23 de diciembre de 2026**

**Versión evaluada: 0.29.1. Anexo técnico de propuestas y pruebas. El resumen ejecutivo y el parche candidato constituyen la entrega principal.**

**Recomendación:** conservar la coordinación y trazabilidad que ya ofrece Concord y añadir una constitución común que gobierne los cambios, la colaboración, las incidencias y la validación de entregas. Priorizar los controles de mayor impacto sin bloquear innecesariamente el trabajo. La directriz que gobierna todo el proyecto es alcanzar el resultado favorable definido de antemano, no limitarse a entregar una modificación.

## 1. Introducción y objetivo

Concord MCP aborda un problema que se vuelve importante cuando varios agentes de programación trabajan sobre un mismo proyecto: evitar que se estorben, conocer quién es responsable de cada tarea y conservar la comunicación y la evidencia de lo realizado.

Mi punto de partida es que coordinar agentes no debería consistir únicamente en detectar colisiones de archivos. Si estos agentes fueran personas que integran una pequeña empresa de desarrollo, necesitarían también reglas en común, roles, mecanismos de integración, procedimientos de cambio y una manera de responder a incidencias. La propuesta que presento conserva las capacidades reales de Concord e incorpora ese nivel de organización.

El objetivo es identificar fortalezas y oportunidades a partir de pruebas concretas, explicar por qué propongo cada cambio y definir cómo podría implementarse y comprobarse.

## 2. Análisis del sistema actual

Concord se sitúa entre el entorno de trabajo de cada agente y el proyecto compartido. Ofrece herramientas MCP para iniciar, consultar, actualizar, transferir y finalizar trabajo; una CLI permite acceder a esas operaciones. Las tareas guardan propietario, alcance, estado y versión. Los agentes pueden registrar decisiones, mensajes, hallazgos, bloqueos, evidencia y solicitudes de traspaso; el almacenamiento local compartido conserva información y eventos en SQLite. Los adaptadores ayudan a integrar los entornos compatibles y a mantener sesiones alcanzables para mensajes. La comprobación de colisiones puede incorporarse a hooks o CI.

```mermaid
flowchart TD
  F["Agente Frontend"] --> C["Concord MCP"]
  B["Agente Backend"] --> C
  Q["Agente QA"] --> C
  C --> R["Tareas · mensajes · reservas<br/>versiones · evidencia"]
  R --> P["Proyecto compartido"]
```

**Fortalezas:** coordinación entre entornos diferentes, detección temprana de solapamientos, propiedad definida, versiones que protegen cambios obsoletos, recuperación de trabajo abandonado, recibos de mensajes y trazabilidad. Estas son bases aprovechables: no planteo reemplazar Concord por un orquestador nuevo.

## 3. Metodología

**Mi método de trabajo:** separo cada problema de la operación general para entender por qué no funciona y qué le falta para alcanzar un estado funcional. Antes de intervenir, acoto el caso de éxito: cuál es el resultado esperado y cómo voy a comprobarlo. A partir de ahí, pruebo las alternativas necesarias, evalúo sus resultados y corrijo el enfoque cuando no funcionan. No considero resuelto el problema ni lo devuelvo como solucionado hasta tener evidencia de que cumple el criterio de éxito. Mi prioridad es conseguir el objetivo sin perder de vista las restricciones y el funcionamiento del resto del sistema.

`Problema aislado → causa → resultado esperado → solución → prueba → cierre verificado`

La revisión se basó en el [repositorio de Concord MCP](https://github.com/Get-Concord-AI/concord-mcp), su [documentación en español](https://github.com/Get-Concord-AI/concord-mcp/blob/main/README.es.md), la documentación de la demo y el paquete 0.29.1. Se preparó un laboratorio aislado con Node.js, Git y repositorios desechables. E01–E07 y E09 utilizaron la CLI real con identidades simuladas; E08 ejercitó una función exportada del paquete con un ejecutor controlado. No se modificó el proyecto original ni se ejecutó la demo entre dos modelos autenticados en vivo.

Para cada escenario se conservó un script reproducible y se verificó el estado devuelto por Concord, no solo el mensaje de éxito. Algunas pruebas simulan deliberadamente una condición adversa. E04 es una prueba independiente de incompatibilidad de interfaces; no demuestra un defecto en la detección de solapamientos. E03 reproduce una incidencia ya reportada por la comunidad, no un hallazgo original.

## 4. Resultados de la evaluación

### E01 · Reservas y solapamientos

**Hallazgo:** Frontend y Backend reservaron el mismo archivo, recibieron aviso y ambos quedaron activos. El comando de comprobación exacta devolvió código 1; una reserva adicional acumuló archivos. Archivos distintos en una carpeta podían generar un aviso preventivo sin que la comprobación exacta fallara. **Interpretación:** la detección es útil; conviene expresar intención de colaboración y permitir liberar explícitamente un alcance que ya no se necesita. Origina P01.

### E02 y E03 · Traspaso y vencimiento

**Hallazgo:** la oferta conserva al responsable; la aceptación obsoleta se rechaza y la versión correcta transfiere la tarea con evidencia e historial. Una aceptación caducada mantuvo al propietario original y registró expirada, pero devolvió código 0 ([issue #545](https://github.com/Get-Concord-AI/concord-mcp/issues/545), reproducido). **Interpretación:** éxito de procesar una solicitud no equivale a éxito de transferir responsabilidad. Origina P03 y parte de P05.

### E04 · Integración sin conflictos de archivos

**Hallazgo:** un frontend enviaba `email` y el backend esperaba `correo`. No existían solapamientos, pero la integración devolvió 400 en vez de 200. Un contrato común y una comprobación de integración permitieron corregirlo. **Interpretación:** dos agentes pueden trabajar sin pisarse y, aun así, producir piezas incompatibles. Origina P02.

### E05 · Disponibilidad y mensajes

**Hallazgo:** agentes registrados figuraban activos aunque no tenían receptor alcanzable. Un mensaje quedó en cola, con entrega y lectura pendientes; repetir su clave de idempotencia no creó duplicados. **Interpretación:** enviar, entregar, reconocer y responder son actos distintos. Origina P04 y P06.

### E06 · Autoridad sobre decisiones

**Hallazgo:** Frontend pudo añadir un hallazgo, pero no reemplazar unilateralmente una decisión de Backend; el propietario sustituyó la decisión y ambas versiones quedaron en el historial. **Interpretación:** el mecanismo de autoridad e historial existe por tarea. Falta definir, en mi propuesta, un ámbito normativo común que no pertenezca a un agente. Origina P02 y P05.

### E07 · Abandono y recuperación

**Hallazgo:** se rechazó una reasignación forzada mientras el propietario estaba presente. Al simular 31 minutos de inactividad solo mediante las marcas de tiempo de un agente en una base desechable, se permitió solicitar recuperación de trabajo sin responsable humano; el nuevo agente asumió la propiedad únicamente después de aceptar. Las dos transiciones quedaron registradas. **Interpretación:** mantener la recuperación disponible sin confundirla con un consentimiento del ausente. Origina la ampliación de P03.

### E08 · Diagnóstico ambiguo

**Hallazgo:** la función real de comprobación de adaptadores, usando resultados inyectados, no emitió aviso cuando estaba sana, cuando el resultado era inconcluso ni cuando el ejecutor rechazó la comprobación. Problemas conocidos de instalación o reparación sí generaron aviso. No se reprodujo un timeout real del proceso hijo. **Interpretación:** falta de aviso no es verificación de salud. Origina P06.

### E09 · Evidencia de revisión

**Hallazgo:** un archivo deliberadamente inválido falló `node --check` (código 1). Concord rechazó un resultado medido sin procedencia; aceptó su registro como autorreporte explícito del agente, aun cuando era contradictorio, y marcó la tarea lista para revisión. **Interpretación:** listo para revisar no significa aprobado; Concord registra procedencia, no sustituye una ejecución independiente de pruebas. Origina P07.

### Matriz de áreas de oportunidad y acciones correctivas

Cada fila aísla un problema de la operación general. El criterio de cierre es el resultado observable esperado, no solamente la implementación de un cambio. Los casos son mejoras propuestas salvo donde se identifica explícitamente una incidencia ya reproducida.

| Área de oportunidad (evidencia) | Cambio concreto | Resultado esperado / criterio de cierre |
| --- | --- | --- |
| **1. Reservas ambiguas y colisiones (E01)** | Tres estados visibles: disponible, ocupado exclusivo y ocupado colaborativo; distinguir conflicto de colaboración. P01. | Una reserva informa su intención; otra edición incompatible se detecta y una colaboración autorizada se coordina. |
| **2. Alcance acumulativo (E01)** | Permitir liberar archivos específicos sin cerrar la tarea ni perder historial. P01. | El archivo liberado deja de estar reservado; el resto del alcance y su responsable permanecen. |
| **3. Integración incompatible sin colisión (E04)** | Contratos versionados de interfaz, roles especializados y fase conjunta de integración. P02. | Frontend y Backend acuerdan el mismo esquema; la prueba de integración detecta discrepancias y valida la corrección. |
| **4. Acuerdos sin gobernanza común (E06)** | Constitución única, reglas humanas prioritarias y acuerdos técnicos con procedimiento de modificación. P02. | Todos consultan la misma versión; ningún agente modifica unilateralmente reglas humanas o comunes. |
| **5. Traspaso caducado con código de éxito (E03, issue #545)** | Distinguir estado de negociación y operación: pendiente, rechazado, retirado, vencido o transferido; éxito solo tras persistencia verificada. P03. | La aceptación vencida no se comunica como traspaso realizado y conserva propietario. |
| **6. Conformidad y comunicación de cambios de responsabilidad (E02)** | Acta bilateral ligada a la misma versión y evento confirmado para todo el equipo. P03/P05. | Sin dos conformidades válidas no hay traspaso ordinario; el equipo verifica el cambio y recupera eventos perdidos. |
| **7. Cambios compartidos sin seguimiento posterior (E04/E06)** | Solicitud bilateral, actualización versionada, aviso general y periodo de observación con incidencias vinculadas. P05. | No se aplica una enmienda unilateral; no se cierra hasta comprobar el resultado y resolver las incidencias asociadas. |
| **8. Envío, recepción y respuesta confundidos (E05)** | Dos compromisos medibles con sus plazos; alerta diferenciada por incumplimiento. P04. | Un envío pendiente no se interpreta como recepción; el acuse no sustituye la respuesta; no se duplican incidencias. |
| **9. Abandono y reincorporación (E07)** | Umbral humano configurable, alerta crítica, recuperación aceptada, reincorporación bilateral supervisada, respaldo consultivo y escalado humano. P03. | El trabajo tiene continuidad, las firmas pendientes no detienen por sí solas la operación, los avances se verifican y el humano conoce las alertas. |
| **10. Diagnóstico inconcluso indistinguible de sano (E08/E05)** | Panel al inicio de sesión con salud del adaptador y conexión por separado; cinco estados claros y avisos humanos ante errores de comunicación. P06. | No se informa OK sin verificación positiva; los problemas persistentes o críticos se escalan sin detener al equipo disponible. |
| **11. Autorreporte sin verificación independiente (E09)** | Autoauditoría obligatoria sin excepciones, casos desde el inicio, salida esperada y real, evidencia y revisión conforme al reglamento. P07. | No se admite una entrega sin auditoría; una prueba pendiente o fallida jamás figura como aprobada. |

La propuesta no considera toda limitación como un defecto de Concord. Algunos cambios extienden mecanismos existentes (versiones, reservas, recibos, recuperación y procedencia). Cada área tiene un caso de éxito explícito. Una primera implementación que no satisface el criterio obliga a revisar la causa, ajustar la solución y volver a probar. Solo cuando se cumplen todos los criterios de aceptación aplicables y la evidencia demuestra el resultado esperado se considera resuelta; en caso contrario, se conserva como pendiente con sus bloqueos y acciones siguientes. No confundir avance con satisfacción completa del objetivo.

## 5. Propuesta de mejora

### P01 · Disponibilidad por alcance (E01)

**Analogía:** una puerta de baño público indica si está libre u ocupada. Añadiría un tercer estado que indique «estoy trabajando aquí, pero puedes colaborar».

- Disponible: otro agente puede solicitar el alcance.

- Ocupado exclusivo: requiere coordinación antes de modificarlo.

- Ocupado colaborativo: admite aportaciones delimitadas sin perder al responsable principal.

**Acción:** incorporar el estado a las reservas existentes; mostrar conflicto como una condición distinta, permitir solicitudes de colaboración y liberar archivos específicos conservando el historial. El trabajo conjunto no se limita a solucionar incidencias.

**Validación:** la reserva exclusiva detecta una colisión; dos agentes pueden colaborar con alcances coordinados sin permitir escrituras simultáneas inseguras.

### P02 · Constitución única del proyecto y contratos (E04, E06)

**Analogía:** si cada ciudadano tuviera una versión diferente de la Constitución mexicana, aplicar las reglas sería imposible. Propongo un archivo oficial, estable y accesible a todos, como reglas de oro escritas en una plaza: ningún agente es su propietario individual.

La constitución es una guía estable que referencia contratos técnicos comprobables en código. Los cambios internos locales no la modifican; los compartidos implican solo a afectados, los críticos requieren al humano. El archivo contiene reglas humanas prioritarias, metodología (ágil o cascada), patrones de arquitectura, buenas prácticas, roles y acuerdos técnicos que los agentes pueden proponer y el humano modificar. Por ejemplo, Frontend y Backend no deciden por separado cómo nombrar un campo compartido; pactan una interfaz verificable y coordinan su integración. El estado dinámico y el historial se guardan aparte, sin otra copia normativa editable.

**Acción:** consultar y citar la versión vigente antes de ejecutar tareas; organizar roles especializados con fases de integración; exigir contratos y pruebas de aceptación cuando haya dependencias. La mesa de incidencias permite plantear problemas, evaluar soluciones colectivamente, designar responsable y comprobar su cierre. No confundir esa mesa con la colaboración planificada.

**Validación:** una regla humana no puede ser reemplazada por agentes; una versión obsoleta se detecta; un contrato contradictorio falla la prueba de integración.

### P03 · Traspaso bilateral, recuperación y reincorporación (E02, E03, E07)

**Analogía:** un matrimonio solo se celebra cuando ambas partes dan su conformidad. Una negativa o caducidad no es un fallo técnico. Del mismo modo, una tarea no cambia de responsable sin consentimiento válido de ambas partes sobre la misma versión.

```mermaid
flowchart TD
  S["Solicitud de traspaso"] --> A{"¿Ambas partes conformes<br/>y solicitud vigente?"}
  A -- "No" --> N["Propietario sin cambio"]
  A -- "Sí" --> V["Verificar y persistir cambio"]
  V --> E["Notificar al equipo<br/>y registrar historial"]
```

Inspirado en el principio de verificación compartida de Bitcoin, todos deben poder consultar el registro de cambios y recuperar eventos perdidos. No se necesita blockchain; el historial de Concord es una base suficiente. Solo devolver éxito del traspaso cuando el cambio se haya persistido; la falta de conformidad mantiene al propietario original.

**Abandono:** el humano fija el plazo, con sugerencias de los agentes. Vencido el plazo conforme al protocolo, se abre una incidencia crítica, se informa al humano y al grupo, y un agente acepta la recuperación. No se inventa la firma del ausente.

**Reincorporación:** el agente que vuelve solicita recuperar la tarea mediante conformidad bilateral. Quien la rescató supervisa avances y firma las comprobaciones pactadas. Si falta una firma, se alerta en el tablón y al humano, pero el agente sigue trabajando y continúa el seguimiento. El avance queda sin validar; no se bloquea trabajo autorizado por una mera formalidad pendiente.

Tras la auditoría externa, se modificó la idea original de testigos: otros agentes pueden aportar evidencia y ofrecerse como respaldo, pero no tienen autoridad para certificar o cerrar una incidencia crítica. Si falta la conformidad del supervisor se escala al humano, con evidencia; el trabajo autorizado continúa. Toda reincidencia y resolución se notifica al humano. No se garantiza independencia de identidades locales; el prototipo representa agentes cooperativos. El seguimiento concluye por criterios verificables definidos en el reglamento.

**Validación:** pedir una tarea sin consentimiento no cambia su propiedad; una caducidad no se anuncia como éxito; la recuperación y reincorporación conservan el historial; dos ofertas de respaldo no cierran por sí solas la alerta; la recuperación requiere la autoridad y aceptación correspondientes.

### P04 · Comunicación con dos compromisos (E05)

**Propuesta:** no confundir recepción con respuesta formal. Primero el agente confirma que recibió y se compromete a atender la solicitud; después responde con una decisión, solución o impedimento dentro del plazo acordado.

```mermaid
flowchart TD
  S["Enviado"] --> D["Entregado"]
  D --> A["Recepción reconocida"]
  A --> R["Respuesta formal"]
  D -- "Vence plazo" --> I["Incidencia"]
  A -- "Vence plazo" --> I
```

**Acción:** aprovechar los recibos de Concord, definir plazos según urgencia, generar una sola incidencia por etapa incumplida y permitir reprogramación justificada. Los avisos informativos no necesitan siempre una respuesta. Escalar incidencias críticas al humano.

**Validación:** un mensaje en cola no se considera recibido; reconocerlo no equivale a contestarlo; un plazo vencido genera una incidencia identificable sin duplicados.

### P05 · Gestión de cambios compartidos (E04, E06, E02/E03)

**Propuesta:** para cambiar acuerdos comunes como `email` a `correo`, las partes afectadas firman las mismas condiciones y versión. El usuario conserva autoridad sobre las reglas humanas. Si cambian los términos o la versión base, hay que renovar las conformidades.

```mermaid
flowchart TD
  S["Solicitud"] --> F["Firmas"]
  F --> A["Aplicar y verificar"]
  A --> N["Notificar al grupo"]
  N --> O["Periodo de observación"]
  O --> I{"¿Incidencias?"}
  I -- "Sí" --> R["Resolver y verificar"]
  R --> C["Cerrar seguimiento"]
  I -- "No; plazo cumplido" --> C
```

**Acción:** registrar la solicitud, motivo, afectados, plazos y comprobaciones; verificar la persistencia de la nueva versión, notificar a todo el equipo y observar consecuencias durante un periodo configurable. Separar aprobación de aplicación y de cierre. Si aparece una incidencia, resolverla y comprobar la solución antes de cerrar.

**Validación:** una firma sola no modifica el contrato; cambios obsoletos no se aplican; el evento confirmado se publica una vez; el cierre exige resultados comprobados.

### P06 · Panel de diagnóstico tipo ping (E05, E08)

**Analogía:** una prueba de red muestra quién responde y quién no. No se necesita crear un mecanismo pesado de supervisión para cada comprobación rutinaria.

**Acción:** mostrar al humano al inicio de cada sesión un panel con adaptador y conexión como dos columnas, estado y hora de comprobación. Estados: comprobando, OK, error identificado, sin respuesta y no verificado. Informar al humano de errores o impedimentos de comunicación; las condiciones persistentes o críticas se elevan además al tablón. Reintentar y actualizar el panel sin bloquear a quienes pueden seguir.

**Validación:** no mostrar OK ante un fallo del propio diagnóstico; separar un adaptador sano de un agente inalcanzable; notificar errores de comunicación y evitar duplicados.

### P07 · Autoauditoría obligatoria en cada entrega (E09)

**Propuesta:** desde que comienza una tarea, el agente define casos de prueba y salidas esperadas. En cada entrega de código, sin excepciones, adjunta la tabla cumplimentada, resultado real, evidencia y resumen breve de lo que hizo. Un caso no ejecutado se registra como tal.

| Caso | Entrada | Salida esperada | Resultado real | Estado |
| --- | --- | --- | --- | --- |
| T01 | Email válido | 200 | 200 | Pasó |
| T02 | Falta el email | 400 | 400 | Pasó |
| T03 | Email inválido | 400 | No ejecutado | Pendiente |

*Ejemplo ilustrativo de la plantilla; estos tres resultados no corresponden a una nueva prueba ejecutada.*

**Acción:** vincular evidencia, autor y alcance a la versión exacta entregada. Rechazar una entrega que carezca de autoauditoría. Diferenciar presentación para revisión de aceptación final: no declarar aprobada una prueba fallida o pendiente. Exigir verificación independiente cuando lo establezca el reglamento. Un reporte del propio agente no sustituye dicha prueba.

**Validación:** no se admite una entrega sin tabla y resumen, ni se satisface una comprobación obligatoria sin resultado válido y evidencia.

## 6. Plan de implementación

La entrega de GitHub incluye un prototipo independiente, no una reimplementación del producto. El archivo `prototype/constitution.json` reúne las reglas y parámetros ilustrativos configurables. Se implementó un modelo de referencia en `prototype/coordinator.mjs` y una demostración en `prototype/demo.mjs`: el modelo ejecuta reservas y colaboración, conformidades bilaterales, observación de cambios, comunicación, recuperación supervisada, diagnósticos y autoauditoría.

```mermaid
flowchart TD
  H["Humano: autoridad y alertas"] --> C["Constitución única vigente"]
  C --> R["Reservas y roles"]
  C --> T["Cambios bilaterales"]
  C --> A["Autoauditoría"]
  R --> E["Mensajes · incidentes · estado"]
  T --> E
  A --> E
  E --> P["Historial verificable y panel"]
```

| Fase | Acción | Criterio de aceptación |
| --- | --- | --- |
| 1 | Cargar constitución y exigir autoauditoría | Se rechaza una entrega incompleta; se distingue declaración de verificación. |
| 2 | Incorporar disponibilidad, contratos y traspasos | Las reservas respetan intención; cambios requieren versión y conformidad. |
| 3 | Ejecutar comunicación, incidencias y recuperación | Plazos, asistencia de respaldo y escalado humano funcionan sin bloquear trabajo autorizado. |
| 4 | Mostrar panel, avisar al humano y cerrar con evidencia | Los estados son inequívocos y el historial permite verificar el resultado. |

Se ejecutaron doce casos de aceptación automatizados del modelo de referencia: 12 aprobados, 0 fallidos. La demostración también ejecutó un ejemplo de contrato de interfaz, rechazó una entrega sin autoauditoría y cerró la tarea después de comprobar las salidas esperadas. Se simulan agentes, firmas, tiempo, avisos y estado compartido en memoria: no se autentican agentes reales, no se entregan notificaciones reales ni se persiste una transacción de producción. La integración futura debe aprovechar transiciones versionadas, historial y recibos de Concord, con almacenamiento durable, autorización y validación de concurrencia. No atribuir al producto oficial las funcionalidades del prototipo.

## 7. Conclusiones y prioridades

Concord ya aporta mecanismos sólidos de coordinación. La oportunidad no radica en añadir complejidad indiscriminadamente, sino en convertir esos mecanismos en acuerdos de trabajo comprensibles y comprobables. Priorizo: (1) respuestas inequívocas y autoauditoría, (2) constitución y cambios bilaterales, (3) recuperación e incidencias sin detener trabajo innecesariamente, (4) panel y alertas claras.

La idea que une las propuestas es organizar agentes como un equipo humano de ingeniería: especialización sin aislamiento; colaboración sin apropiación; trazabilidad sin vigilancia innecesaria; productividad sin confundir ausencia de incidencias con calidad demostrada. La implementación debe ser proporcional al proyecto y la autoridad final corresponde al usuario. Mi compromiso profesional es perseverar, corregir y comprobar hasta satisfacer plenamente el caso de éxito acordado. Si la evidencia aún no lo demuestra, no presentaré el problema como solucionado.

**Estado:** nueve experimentos documentados; siete propuestas; modelo cooperativo revisado con 12/12 pruebas. Se añade una corrección candidata al código fuente oficial de la incidencia #545, con 44/44 pruebas relevantes, verificación CLI y compilación. Las propuestas ampliadas son trabajo futuro: no constituyen una garantía de identidad, persistencia ni integración de producción. La suite completa incluye fallos de entorno antes y después del parche, sin fallos nuevos por nombre en la comparación. Consultar el resumen ejecutivo y las evidencias del parche.
