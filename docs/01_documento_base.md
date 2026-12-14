---
title: "Documento base del SGSI — NutriAnimales S.A."
subtitle: "Proyecto II · BCD 9220 · LEAD University · III cuatrimestre 2026"
---

**Versión:** 1.1 · **Fecha:** 12 de diciembre de 2026 · **Integrantes:** Julio Gutiérrez Orozco, María José Miranda López, Rubén Guevara Hernández, Jafet Rojas Carranza, Dayan Abarca Brenes

# 1. Propósito

Este documento es la base del Sistema de Gestión de Seguridad de la Información (SGSI) de NutriAnimales S.A., empresa ficticia. Desarrolla las cláusulas 4 (contexto), 5 (liderazgo) y 6 (planificación) de la norma ISO/IEC 27001:2022. Define qué se protege, quién responde por ello, qué riesgos existen y cómo se tratan. Es el marco del Proyecto II, que gestiona la infraestructura con GLPI como herramienta de gestión de servicios de TI (ITSM) y de configuración (CMDB), integrada con N8N y Telegram.

El documento se complementa con la política de control de cambios (`02_politica_cambios`), el registro de riesgos (`03_registro_riesgos`), la Declaración de Aplicabilidad (`04_SoA`) y el informe de auditoría interna (`05_informe_auditoria`).

# 2. Contexto de la organización (cláusula 4.1)

NutriAnimales S.A. produce y distribuye alimento balanceado para animales. Su operación depende de una base de datos con información de clientes, pedidos y productos, y de automatizaciones que avisan al equipo de TI cuando algo ocurre. La infraestructura es un servidor Linux (`nutrianimales-srv01`) que ejecuta sus servicios en contenedores con Docker Compose.

En el Proyecto I se construyó el monitoreo de PostgreSQL con alertas por Telegram. Ese trabajo permitía saber qué estaba ocurriendo, pero no quedaba registro formal de quién atendía cada problema, en cuánto tiempo ni con qué autorización se cambiaba algo. El Proyecto II responde a esa brecha.

## 2.1 Cuestiones internas

- Dependencia de un solo servidor para todos los servicios.
- Equipo de TI reducido, por lo que las tareas repetitivas deben automatizarse.
- Necesidad de trazabilidad: cada cambio e incidente debe poder demostrarse.
- Credenciales y tokens que deben mantenerse fuera del repositorio de código.

## 2.2 Cuestiones externas

- Obligaciones legales sobre el tratamiento de datos personales.
- Riesgo de accesos no autorizados por SSH.
- Expectativa de clientes y proveedores de que sus datos se cuiden.
- Dependencia de servicios externos, como la API de Telegram para notificar.

# 3. Partes interesadas (cláusula 4.2)

| Parte interesada | Necesidad o expectativa | Cómo se atiende |
|---|---|---|
| Gerencia | Continuidad del servicio y evidencia de cumplimiento | SLA, informes y auditoría interna |
| Equipo de TI | Detectar, gestionar y documentar incidentes y cambios | GLPI, N8N y alertas por Telegram |
| Clientes y proveedores | Confidencialidad e integridad de sus datos | Control de acceso, TLS y control de cambios |
| Empleados | Protección de sus datos personales | Cumplimiento de la Ley 8968 |
| PRODHAB | Tratamiento de datos conforme a la ley | Medidas de seguridad documentadas |
| Auditor interno y docente | Evidencia verificable | Tickets, cambios y problemas en GLPI |

# 4. Alcance del SGSI (cláusula 4.3)

El alcance es la gestión de la seguridad de la infraestructura tecnológica de NutriAnimales S.A. en el servidor `nutrianimales-srv01`, incluyendo su configuración de acceso remoto y los contenedores del stack, así como los procesos de incidentes, problemas, cambios, configuración y niveles de servicio registrados en GLPI.

| Activo | Función | Importancia |
|---|---|---|
| `nutrianimales-srv01` | Servidor que aloja todo el stack | Crítica |
| `sshd_config` | Define el acceso remoto al servidor | Crítica |
| `nutrianimales_db` | Base de datos PostgreSQL | Crítica |
| `nutrianimales_n8n` | Automatización y alertas | Alta |
| `nutrianimales_nginx` | Proxy con HTTPS | Alta |
| `nutrianimales_glpi` | ITSM y CMDB | Alta |
| `nutrianimales_glpi_db` | Base de datos de GLPI | Alta |
| `nutrianimales_pgadmin` | Administración de la base de datos | Media |
| `nutrianimales_filebeat` | Recolección de registros | Media |

**Exclusiones.** Quedan fuera los equipos personales de los usuarios, la infraestructura de terceros (incluida la de Telegram) y los aspectos físicos del local, ya que el proyecto se ejecuta en un entorno de laboratorio. El archivo `sshd_config` que se vigila en las pruebas es una copia de laboratorio.

**Interfaces.** N8N se comunica con GLPI por su API REST y con Telegram por su Bot API. El script de verificación envía el hash a N8N por HTTPS.

# 5. Requisito legal: Ley 8968

La Ley 8968, de Protección de la Persona frente al Tratamiento de sus Datos Personales (Costa Rica), obliga a quien trata datos personales a protegerlos. Para este SGSI son relevantes:

- **Calidad de la información:** los datos deben ser exactos y usarse para el fin con que se recogieron.
- **Seguridad de los datos (artículo 10):** se deben adoptar medidas técnicas y de organización que eviten su alteración, pérdida o acceso no autorizado.
- **Deber de confidencialidad (artículo 11):** quienes intervienen en el tratamiento deben guardar secreto.

El SGSI contribuye al cumplimiento con el control de cambios sobre la configuración de acceso (A.8.9 y A.8.32), el inventario de activos (A.5.9) y la respuesta documentada a incidentes (A.5.26). Este proyecto no sustituye una revisión legal completa.

# 6. Liderazgo (cláusula 5)

## 6.1 Compromiso de la dirección

La gerencia aprueba este documento y la política, asigna responsabilidades, pone a disposición las herramientas y revisa los resultados de la auditoría interna.

## 6.2 Política general de seguridad de la información

> NutriAnimales S.A. protege la confidencialidad, integridad y disponibilidad de su información y de su infraestructura, cumple la legislación aplicable y mejora de forma continua su gestión de la seguridad.

Para cumplirla, la organización se compromete a:

1. Mantener en la CMDB de GLPI un inventario actualizado de sus activos.
2. Vigilar la configuración crítica con una línea base (hash SHA-256) y modificarla solo con un Change aprobado.
3. Registrar y resolver los incidentes de seguridad dentro del SLA definido.
4. Proteger las credenciales, que se guardan en `.env` y nunca se publican.
5. Cumplir la Ley 8968.
6. Revisar el SGSI mediante auditorías internas y corregir las no conformidades.

## 6.3 Roles y responsabilidades

| Rol | Responsabilidades |
|---|---|
| Gerencia | Aprueba la política y los cambios críticos; asigna recursos |
| Responsable de TI | Opera GLPI y N8N, atiende incidentes y ejecuta cambios |
| Auditor interno | Revisa tickets, cambios y SLA; registra no conformidades |
| Usuarios | Informan comportamientos anómalos |

En el laboratorio una misma cuenta de GLPI cumple varios roles. En una organización real, quien solicita un cambio no debería ser quien lo aprueba.

# 7. Planificación (cláusula 6)

## 7.1 Metodología de riesgos

Se usa un análisis cualitativo. La probabilidad y el impacto se califican de 1 a 5 y el nivel es el producto de ambos: de 1 a 5 bajo, de 6 a 14 medio y de 15 a 25 alto. Los tratamientos posibles son mitigar, aceptar, transferir o evitar.

## 7.2 Riesgos principales

| ID | Riesgo | Nivel | Tratamiento principal |
|---|---|---|---|
| R1 | Modificación no autorizada de `sshd_config` | Alto | Línea base, alertas y control de cambios |
| R2 | Inventario de activos desactualizado | Medio | CMDB revisada en cada auditoría |
| R3 | Incidente crítico fuera del SLA | Medio | SLA de 1 hora y alerta C3 |
| R4 | Fuga de tokens y credenciales | Alto | Secretos solo en `.env`; rotación |
| R5 | Caída del servidor o pérdida de datos | Medio | Respaldos y volúmenes persistentes |

El detalle está en el registro de riesgos.

## 7.3 Objetivos de seguridad

| Objetivo | Indicador | Meta |
|---|---|---|
| Detectar cambios en `sshd_config` | Cambios detectados en las verificaciones | 100 % |
| Gestionar los cambios no autorizados | Incidentes creados automáticamente | 100 % de las detecciones |
| Atender a tiempo | Incidentes críticos cerrados dentro de 1 hora | 100 % |
| Mantener el inventario | Contenedores del stack presentes en la CMDB | Todos |

La detección depende de que el script se ejecute. En las pruebas se ejecutó a mano; en operación debe programarse con cron.

## 7.4 Controles seleccionados

La Declaración de Aplicabilidad selecciona cuatro controles del Anexo A, los que la infraestructura puede evidenciar directamente: A.5.9 Inventario de activos, A.5.26 Respuesta a incidentes, A.8.9 Gestión de la configuración y A.8.32 Gestión de cambios.

# 8. Operación, evidencia y revisión

El flujo de operación es **detecta, decide, gestiona y notifica**: el script calcula el hash, N8N lo compara y consulta a GLPI, GLPI registra el incidente, el cambio y el problema, y Telegram avisa al equipo.

La evidencia se conserva en los registros de GLPI y en la carpeta `evidencias/p2/`, donde cada comando queda guardado con fecha, hora y salida. El documento se revisa en cada auditoría interna, después de un incidente relevante o cuando cambie el alcance.
