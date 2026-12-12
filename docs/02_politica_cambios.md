---
title: "Política de control de cambios — NutriAnimales S.A."
---

**Control ISO/IEC 27001:2022 A.8.32 · ITIL 4 Habilitación de cambios** · Versión 1.0 · 12 de diciembre de 2026

**Objetivo.** Garantizar que ninguna modificación a la configuración crítica (en especial `sshd_config`) se realice sin un Change aprobado en GLPI.

**Alcance.** Servidor `nutrianimales-srv01`, contenedores del stack y archivos de configuración críticos.

**Quién aprueba.**

| Tipo de cambio | Solicita | Aprueba |
|---|---|---|
| Estándar (bajo riesgo, repetible) | Responsable de TI | Responsable de TI |
| Normal (configuración crítica, p. ej. `sshd_config`) | Responsable de TI | Gerencia (validación en GLPI) |
| Emergencia (reversión de un incidente crítico) | Responsable de TI | Gerencia, con registro posterior en máximo 24 h |

**Cómo se registra.**

1. Se crea un ticket de **Change** en GLPI con: descripción, justificación, plan de implementación, **plan de reversión** y categoría "Seguridad - Cambio de configuración".
2. Se solicita la validación al aprobador desde la pestaña *Aprobaciones*; queda registrada la fecha y el comentario del aprobador.
3. Con el Change en estado *Aceptado/Aprobado* se ejecuta la modificación.
4. Tras ejecutar, se verifica el hash con `scripts/hash_sshd.sh`; el Change se marca como *Resuelto/ejecutado* con evidencia.
5. Si cambia la configuración sin Change aprobado, N8N dispara las alertas C1 y C2 y crea un incidente crítico con SLA de 1 hora; el equipo debe aprobar un Change y revertir.

**Registro y trazabilidad.** El historial del ticket (creación, aprobación, reversión y cierre) es el registro oficial. Los Changes y su evidencia se conservan en GLPI.

**Revisión.** La política se revisa en cada auditoría interna o ante un incidente relacionado.
