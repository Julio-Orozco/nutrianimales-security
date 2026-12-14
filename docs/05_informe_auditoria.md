---
title: "Informe de auditoría interna — NutriAnimales S.A."
subtitle: "Proyecto II · Revisión del ciclo de remediación de sshd_config"
---

**Fecha:** 12 de diciembre de 2026 · **Auditores:** Julio Gutiérrez Orozco, María José Miranda López, Rubén Guevara Hernández, Jafet Rojas Carranza, Dayan Abarca Brenes · **Norma de referencia:** ISO/IEC 27001:2022 (A.5.9, A.5.26, A.8.9, A.8.32)

# 1. Objetivo y alcance

Verificar que el proceso de detección, gestión y cierre de un cambio no autorizado en `sshd_config` quedó documentado en GLPI. La auditoría se centra en el **proceso**: se revisaron el incidente #1, el Change #1, el problema #1 y el SLA crítico de 1 hora, además del incidente #2 usado para probar C3.

# 2. Verificaciones realizadas

| Verificación | Resultado | Evidencia |
|---|---|---|
| Incidente #1 creado automáticamente con hash y SLA de 1 hora | Conforme | Ticket #1: apertura 16:36:44, vence 17:36:44 |
| Change aprobado antes de revertir | Conforme | Change #1, validación aprobada 16:37:08 |
| Cierre automático por N8N dentro del SLA | Conforme | Cerrado 16:37:14 (30 s tras la apertura) |
| Problema con causa raíz vinculado al incidente | Conforme | Problema #1 vinculado al ticket #1 |
| Alerta C3 con umbral reducido | Conforme tras corrección | Ticket #2, alerta 16:45:33 |

Se verificó que el cambio aprobado y el cierre del incidente quedaron documentados en el historial del ticket.

# 3. No conformidades

## NC-01 — Incidente automático sin responsable asignado (A.5.26)

- **Hallazgo:** el incidente #1 creado por N8N no tenía solicitante ni técnico asignado; nadie quedaba designado como responsable de la respuesta.
- **Registro en GLPI:** ticket #3 (categoría "Auditoría - No conformidad").
- **Acción correctiva:** el flujo G1 asigna ahora solicitante y técnico al crear el incidente (`_users_id_requester` y `_users_id_assign`). Se verificó en el incidente #7 (13 de diciembre), que se creó con solicitante y técnico. Registrada como tarea del ticket #3.

## NC-02 — Alerta C3 inexacta por zona horaria (A.8.9 / A.5.26)

- **Hallazgo:** la primera alerta C3 informó 363 minutos de antigüedad para un incidente de 3 minutos, porque la fecha de GLPI se interpretó como UTC en vez de America/Costa_Rica.
- **Registro en GLPI:** ticket #4.
- **Acción correctiva:** la antigüedad se calcula ahora con la zona America/Costa_Rica; la siguiente alerta marcó 8 minutos, valor correcto. Se añade la prueba de C3 con umbral reducido antes de cada entrega. Registrada como tarea del ticket #4.

# 4. Conclusión

El proceso cumple los controles evaluados: la configuración tiene línea base (A.8.9), el cambio se aprobó antes de ejecutarse (A.8.32), el incidente se gestionó con SLA (A.5.26) y los activos están en la CMDB (A.5.9). Las dos no conformidades tienen acción correctiva registrada en GLPI.
