# Concord MCP — Evaluación técnica y mejora prioritaria

**David García García | Ingeniería en Sistemas Computacionales | Concord MCP v0.29.1**

Concord ya ofrece herramientas útiles para coordinar agentes: avisos de solapamiento, propiedad versionada, recibos de mensajes y evidencia de revisión. Mi evaluación parte de una pregunta práctica: **¿puede el agente distinguir entre una acción procesada correctamente y un resultado realmente conseguido?** Separé cada problema, definí el resultado esperado y comprobé el estado persistido, no solo el mensaje devuelto.

## Tres hallazgos

| Hallazgo | Comportamiento observado | Acción propuesta |
| --- | --- | --- |
| Asignación o traspaso vencido | La aceptación caducada conserva al propietario anterior, pero devuelve éxito. Reproduce la incidencia pública [#545](https://github.com/Get-Concord-AI/concord-mcp/issues/545). | Expresar el resultado real de aceptación sin revertir el vencimiento. **Parche candidato implementado.** |
| Integración sin conflictos de archivos | Frontend y Backend no se solapaban, pero sus campos `email` y `correo` eran incompatibles. Es una prueba independiente de integración, no un defecto de detección de Concord. | Acordar contratos versionados en código y validarlos antes de aprobar. |
| Evidencia declarada frente a verificada | Concord exigió procedencia para un resultado medido y registró un autorreporte contradictorio como listo para revisión. Listo para revisar no equivale a aprobado. | Autoauditoría breve en cada entrega de código y comprobación independiente de la versión exacta. |

## Una corrección demostrada

El parche propuesto consulta la transición registrada: si venció una asignación o traspaso, comunica `acceptance_status: expired`, indica al propietario vigente y señala que la aceptación solicitada no se realizó, sin tratar la caducidad como avería de la base. La expiración permanece persistida; las aceptaciones válidas no cambian de comportamiento. La CLI publicada devolvía 0 en ambos casos y la CLI recompilada devuelve 1 con mensaje inequívoco, mismo propietario y registro de expiración.

**Verificación:** cuatro comprobaciones MCP fallaban antes del cambio; 44 pruebas relevantes pasan después. Compilación TypeScript correcta. La suite completa conserva los mismos 64 nombres de pruebas fallidas antes y después, incluidos fallos de entorno; no se diagnosticó cada uno. No se reporta como aprobada.

[Parche y reproducción](../patches/README.md) · [Experimentos originales](../experiments/) · [Prototipo y límites](../prototype/README.md)

## Mi propuesta humana

Organizar agentes como una pequeña empresa de ingeniería: responsabilidades delimitadas, reglas comunes, colaboración ordenada y resultados verificables. Como una puerta que muestra disponibilidad, cada reserva distingue intención; como una constitución, el proyecto necesita reglas compartidas. No todo cambio requiere una junta: se distinguen decisiones locales, compartidas y críticas. Propongo aplicar ese principio a los traspasos, la comunicación, las alertas por prioridad y las entregas de código. La recuperación de tareas debe evitar que una incidencia paralice al equipo, pero escalar al humano cuando la evidencia o autoridad sea incierta.

El modelo de referencia y las demás propuestas son **diseño futuro, no integración en producción ni garantía de seguridad contra procesos maliciosos**. Se emplean agentes cooperativos simulados. Los agentes de respaldo pueden aportar evidencia, pero no certificar por sí solos el cierre de incidencias críticas.

**Método y atribución:** definí las analogías, los objetivos y los criterios de éxito, con asistencia de IA para implementar, reproducir, documentar y revisar. No presento una solución como concluida hasta que el resultado observable satisface los criterios acordados.
