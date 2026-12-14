---
title: "Implementación de GLPI para la gestión de servicios de TI (ITSM), configuración (CMDB) y cumplimiento ISO/IEC 27001"
subtitle: "Proyecto de Investigación Aplicada II"
---

# 1. Portada

| | |
|---|---|
| **Institución** | LEAD University |
| **Curso** | BCD 9220 |
| **Periodo** | III cuatrimestre 2026 |
| **Empresa ficticia** | NutriAnimales S.A. |
| **Profesor** | MSc. Joshua Vargas Salas |
| **Integrantes** | Julio Gutiérrez Orozco, María José Miranda López, Rubén Guevara Hernández, Jafet Rojas Carranza, Dayan Abarca Brenes |
| **Fecha de entrega** | 14 de diciembre de 2026 |
| **Repositorio** | `nutrianimales-security`, rama `proyecto-2/glpi-itsm` |

```{=openxml}
<w:p><w:r><w:br w:type="page"/></w:r></w:p>
```

# 2. Contexto y alcance

## 2.1 Continuidad del Proyecto I

El Proyecto I construyó el monitoreo de PostgreSQL, las alertas de rendimiento y el envío de notificaciones por Telegram mediante N8N sobre Docker. Con eso el equipo sabía **qué estaba pasando**. Sin embargo, una alerta no dice quién se hace cargo, en cuánto tiempo debe resolverse, si el cambio que la causó estaba autorizado ni qué se aprendió después.

El Proyecto II responde a otra pregunta: **cómo se gestiona la infraestructura conforme a un estándar y cómo se demuestra**. Para ello se incorpora GLPI como herramienta central de gestión de servicios de TI (ITSM) y de configuración (CMDB), sobre el mismo stack.

| Aspecto | Proyecto I | Proyecto II |
|---|---|---|
| Enfoque | Qué está pasando | Cómo se gestiona y se demuestra |
| Actividad | Monitoreo y alertas | Gobierno, procesos ITIL, cumplimiento y automatización |
| Herramientas | Docker, PostgreSQL, N8N, Telegram | GLPI sobre el stack anterior |

## 2.2 Objetivos

**Objetivo general.** Implementar GLPI como herramienta de ITSM y CMDB en NutriAnimales S.A., integrarla con N8N y Telegram para automatizar la creación y el cierre de incidentes, y respaldarla con un núcleo documental basado en ISO/IEC 27001 e ITIL 4.

**Objetivos específicos.** Documentar contexto, alcance, política y riesgos; elaborar la Declaración de Aplicabilidad con cuatro controles; implementar en GLPI las prácticas de incidentes, problemas, cambios, configuración y SLA; automatizar la detección y gestión de cambios; implementar las alertas C1, C2 y C3; y ejecutar un estudio de caso con su auditoría interna.

## 2.3 Alcance

El alcance es el servidor `nutrianimales-srv01`, su configuración de acceso remoto y los siete contenedores del stack: base de datos PostgreSQL, N8N, Nginx, pgAdmin, Filebeat, GLPI y la base de datos de GLPI. El archivo vigilado es una copia de laboratorio de `sshd_config` (`lab/sshd_config`), para no alterar el acceso real del equipo donde se ejecuta el proyecto.

## 2.4 Arquitectura de la solución

| Componente | Tecnología | Función |
|---|---|---|
| Detección | Bash (`scripts/hash_sshd.sh`) | Calcula el SHA-256 y envía un JSON |
| Decisión | N8N, flujo G1 | Compara con la línea base y consulta GLPI |
| Gestión | GLPI 12.0.3 con MariaDB 10.11 | Incidentes, cambios, problemas, SLA y CMDB |
| Notificación | Telegram Bot API | Alertas C1, C2, C3 y aviso de cierre |
| Infraestructura | Docker Compose | Levanta todos los servicios |

GLPI se agregó al `compose.yaml` del Proyecto I con dos servicios, `glpi` y `glpi-db`, y sus volúmenes propios. GLPI usa MariaDB porque no trabaja sobre PostgreSQL. Su puerto se publica solo en la propia máquina (`127.0.0.1:8081`).

# 3. SGSI: documento base y riesgos

## 3.1 Documentos elaborados

- `01_documento_base`: contexto, partes interesadas, alcance, Ley 8968, política general, roles y planificación.
- `02_politica_cambios`: quién aprueba cada tipo de cambio y cómo se registra.
- `03_registro_riesgos`: cinco riesgos con probabilidad, impacto, nivel y tratamiento.

## 3.2 Relación con las cláusulas 4, 5 y 6

El documento base atiende la **cláusula 4** al describir las cuestiones internas y externas, las partes interesadas y el alcance del SGSI, incluido el requisito legal de la Ley 8968. La **cláusula 5** se refleja en el compromiso de la dirección, la política general y la asignación de roles; la política de cambios concreta ese liderazgo al definir quién autoriza. La **cláusula 6** se cubre con la metodología de riesgos, el registro de riesgos con sus tratamientos, los objetivos de seguridad medibles y la selección de controles en la Declaración de Aplicabilidad.

## 3.3 Metodología y registro de riesgos

La probabilidad y el impacto se califican de 1 a 5. El puntaje es su producto: de 1 a 5 es bajo, de 6 a 14 medio y de 15 a 25 alto.

| ID | Riesgo | Prob. | Imp. | Nivel | Tratamiento |
|---|---|---|---|---|---|
| R1 | Modificación no autorizada de `sshd_config` | 4 | 5 | Alto (20) | Mitigar: línea base, alertas y control de cambios |
| R2 | Inventario de activos desactualizado | 3 | 3 | Medio (9) | Mitigar: CMDB revisada en auditorías |
| R3 | Incidente crítico fuera del SLA | 3 | 4 | Medio (12) | Mitigar: SLA de 1 hora y alerta C3 |
| R4 | Fuga de tokens y credenciales | 3 | 5 | Alto (15) | Mitigar: secretos solo en `.env`, rotación |
| R5 | Caída del servidor o pérdida de datos | 2 | 5 | Medio (10) | Mitigar con respaldos; aceptar el riesgo residual |

El riesgo R1 es el de mayor puntaje y es el que recorre el estudio de caso. Un cambio como permitir el acceso directo del administrador (`PermitRootLogin yes`) amplía mucho la superficie de ataque y puede pasar inadvertido si nadie revisa el archivo.

## 3.4 Protección de secretos

El tratamiento del riesgo R4 se aplicó durante el proyecto: las contraseñas y los tokens viven en `.env`, que no se sube al repositorio; `.env.example` lista las variables sin valores reales; el flujo G1 se guarda con marcadores que se sustituyen al importarlo; y el script que arma el ZIP de entrega verifica que los tokens de GLPI, la contraseña de GLPI y el token de Telegram no queden dentro.

# 4. Declaración de Aplicabilidad (SoA)

El Anexo A de ISO/IEC 27001:2022 tiene 93 controles en cuatro temas: organizacionales, de personas, físicos y tecnológicos. El proyecto mapea cuatro, elegidos porque la infraestructura puede evidenciarlos directamente. Los demás controles no se evalúan en este trabajo.

| Código | Control | Justificación | Evidencia |
|---|---|---|---|
| A.5.9 | Inventario de activos | No se puede proteger lo que no está identificado | CMDB en GLPI |
| A.5.26 | Respuesta a incidentes | Un cambio no autorizado exige atención a tiempo | Tickets con SLA y respuesta documentada |
| A.8.9 | Gestión de la configuración | `sshd_config` define quién puede entrar al servidor | Línea base y alerta C1 |
| A.8.32 | Gestión de cambios | Todo cambio debe autorizarse antes de hacerse | Change aprobado y alerta C2 |

## 4.1 A.5.9 Inventario de activos

**Por qué aplica.** El alcance incluye un servidor y varios contenedores. Sin un inventario no es posible saber qué se afecta cuando ocurre un incidente.

**Cómo se implementa.** La CMDB de GLPI contiene el computador `nutrianimales-srv01` y siete elementos de tipo *appliance*, uno por contenedor, relacionados con el servidor. La carga se hace con `scripts/glpi-configurar.sh`, que puede repetirse sin duplicar registros.

**Dónde está la evidencia.** En GLPI, ficha del servidor y sus relaciones; en `evidencias/p2/`, la salida del script de configuración.

## 4.2 A.5.26 Respuesta a incidentes de seguridad

**Por qué aplica.** Un cambio no autorizado en el acceso remoto es un incidente de seguridad que debe atenderse con rapidez y quedar documentado.

**Cómo se implementa.** N8N crea el incidente con prioridad muy alta y SLA de 1 hora, agrega seguimientos, registra la solución y lo cierra cuando la configuración vuelve a la línea base. La alerta C3 avisa si un incidente crítico supera el plazo.

**Dónde está la evidencia.** Ticket #7, su historial y el problema #5 asociado; ticket #6 para la alerta C3.

## 4.3 A.8.9 Gestión de la configuración

**Por qué aplica.** La configuración segura de SSH debe definirse, vigilarse y no desviarse sin control.

**Cómo se implementa.** La primera ejecución del script fija la línea base con el SHA-256 del archivo. Cada ejecución posterior se compara con ella y una diferencia dispara la alerta C1.

**Dónde está la evidencia.** Hash base `90c2910a…57be` en `evidencias/p2/` y descripción del ticket #7 con el hash detectado.

## 4.4 A.8.32 Gestión de cambios

**Por qué aplica.** Los cambios sin autorización son una fuente directa de fallos y de brechas de seguridad.

**Cómo se implementa.** La política de cambios exige un Change aprobado en GLPI. Al detectar un hash distinto, N8N consulta los Changes aprobados y vigentes; si no hay ninguno, envía C2 y abre el incidente.

**Dónde está la evidencia.** Change #2 con su aprobación y plan de reversión; alerta C2.

![Figura 1. Controles reflejados en GLPI: incidente automático #7 (A.5.26) y no conformidades registradas.](../evidencias/p2/capturas/14_lista_solicitudes.png){width=12cm}

# 5. ITIL 4 implementado en GLPI

## 5.1 Preparación de GLPI

GLPI se instaló por consola en español y se habilitó su API REST. El acceso de N8N usa dos claves: un App-Token que identifica a la aplicación y un token de usuario. Ambos se guardan en `.env`. El cliente de la API se restringió al rango de direcciones de las redes de Docker. La cuenta usada en el laboratorio es la de superadministrador, con permisos sobre Ticket, Change y Problem; en un entorno real convendría un usuario de servicio con solo esos permisos.

El script `scripts/glpi-configurar.sh` crea por la API los SLA, la categoría, los activos y la regla de asignación, de modo que la configuración se puede reproducir.

![Figura 2. API REST habilitada, con acceso por credenciales y por token.](../evidencias/p2/capturas/13_api_habilitada.png){width=11.5cm}

![Figura 3. Cliente de la API activo y limitado a la red de Docker. El token aparece oculto.](../evidencias/p2/capturas/10b_api_cliente.png){width=13.5cm}

![Figura 4. Permisos del perfil de la cuenta de la API sobre solicitudes (Ticket), cambios (Change) y problemas (Problem).](../evidencias/p2/capturas/10c_permisos_perfil.png){width=15cm}

## 5.2 Gestión de la configuración

La CMDB responde qué existe y cómo se relaciona. El servidor `nutrianimales-srv01` está registrado como computador y cada contenedor como *appliance* vinculado a él. Al abrir el servidor se ven los siete servicios que dependen de él; si el servidor falla, se sabe de inmediato qué se ve afectado. Los contenedores se modelaron como appliances relacionados y no como componentes de hardware, porque son servicios y no piezas físicas.

![Figura 5. CMDB: el servidor nutrianimales-srv01 con sus siete contenedores relacionados.](../evidencias/p2/capturas/12_cmdb_relaciones.png){width=13cm}

## 5.3 Gestión de niveles de servicio

Se creó el acuerdo "SLM NutriAnimales" con cuatro plazos de resolución:

| Severidad | SLA de resolución |
|---|---|
| Crítica | 1 hora |
| Alta | 4 horas |
| Media | 8 horas |
| Baja | 24 horas |

Una regla de negocio asigna el SLA crítico a los tickets de la categoría "Seguridad - Cambio de configuración", y el flujo G1 también lo indica al crear el incidente. GLPI calcula la fecha límite: el incidente #7 se abrió a las 20:47:21 con vencimiento a las 21:47:21.

![Figura 6. Los cuatro SLA configurados (GLPI los llama ANS).](../evidencias/p2/capturas/01a_sla_lista.png){width=15cm}

![Figura 7. SLA crítico con tiempo de resolución de 1 hora.](../evidencias/p2/capturas/01b_sla_critico.png){width=13.5cm}

![Figura 8. Incidente #7 con el SLA crítico asignado y su plazo máximo (21:47).](../evidencias/p2/capturas/02_ticket7_sla.png){width=16cm}

## 5.4 Gestión de incidentes

El incidente lo crea N8N sin intervención humana. Incluye título, descripción con el hash detectado y el de la línea base, equipo, hora del script, urgencia, impacto y prioridad muy altos, categoría y SLA. Luego agrega un seguimiento con las alertas enviadas. Cuando el hash regresa a la línea base, añade otro seguimiento, registra la solución y cambia el estado a cerrado. Así, el historial del ticket cuenta lo ocurrido con horas.

![Figura 9. Incidente #7: fecha de apertura, categoría, urgencia, impacto y prioridad.](../evidencias/p2/capturas/15_ticket7_datos.png){width=12.5cm}

![Figura 10. Descripción del incidente #7 con el hash detectado y primer seguimiento de N8N.](../evidencias/p2/capturas/16_ticket7_descripcion.png){width=13cm}

## 5.5 Habilitación de cambios

El Change describe qué se hará y cómo se devuelve, y requiere una validación. El Change #2 se creó desde la interfaz de GLPI a las 20:54:06, se solicitó su aprobación a las 20:56:03 y se concedió a las 20:56:38. GLPI muestra el estado final como "Aplicado", que equivale a "ejecutado".

El flujo solo considera válidos los Changes aprobados que aún no se han aplicado. Durante los ensayos, el Change #2 quedó aprobado y sin marcar como aplicado, y la siguiente modificación se tomó como autorizada. Por eso se mejoró el flujo: ahora N8N registra la solución y deja el Change como aplicado al verificar la reversión, de modo que cada aprobación cubre una sola modificación. En el Change #2 la ejecución se registró manualmente a las 21:55:56; la mejora se comprobó después con el incidente #8 y el Change #3.

![Figura 11. Change #2: plan de reversión, solicitud y respuesta de aprobación.](../evidencias/p2/capturas/17_change2_linea_tiempo.png){width=12.5cm}

![Figura 12. Aprobador, fecha y estado "Concedido" de la validación del Change #2.](../evidencias/p2/capturas/18_change2_aprobacion.png){width=13.5cm}

![Figura 13. Change #2 en estado "Aplicado", que equivale a ejecutado.](../evidencias/p2/capturas/06a_change2_aplicado.png){width=13.5cm}

![Figura 14. Change #2 vinculado con el incidente #7.](../evidencias/p2/capturas/06b_change2_ticket.png){width=14cm}

## 5.6 Gestión de problemas

El incidente restablece el servicio; el problema busca la causa. Al cerrar el incidente, N8N crea un problema vinculado con los síntomas (hash distinto y alertas), el impacto (riesgo de acceso root remoto) y la causa raíz: una edición manual de `sshd_config` sin un Change aprobado. La causa se registra a partir del escenario conocido; en un caso real, el equipo debe revisarla y completarla tras investigar.

![Figura 15. Problema #5: impactos, causa raíz y síntomas en la sección Análisis.](../evidencias/p2/capturas/04a_problema5_causa.png){width=16cm}

![Figura 16. Problema #5 vinculado con el incidente #7.](../evidencias/p2/capturas/04b_problema5_ticket.png){width=14cm}

# 6. Automatización y alertas C1 a C3

## 6.1 Script de detección

`scripts/hash_sshd.sh` calcula el SHA-256 del archivo y envía a N8N, por HTTPS, un JSON con el formato solicitado:

```json
{
  "hash_sshd": "<sha256 de sshd_config>",
  "timestamp": "2026-12-12T22:36:41Z",
  "host": "nutrianimales-srv01"
}
```

La hora del JSON está en UTC; en Costa Rica corresponde a 6 horas menos. La ruta del archivo y la dirección del webhook se configuran con `SSHD_CONFIG_PATH` y `N8N_WEBHOOK_URL`. Admite la opción `--dry-run` para ver el JSON sin enviarlo. En las pruebas se ejecutó manualmente, como permite el enunciado.

## 6.2 Flujo de N8N

| Etapa | Nodo | Función |
|---|---|---|
| 1 | Webhook | Recibe el JSON |
| 2 | Comparar hash | Valida el formato y compara con la línea base |
| 3 | HTTP a GLPI | Consulta Changes; crea o cierra el incidente y registra el problema |
| 4 | Telegram | Envía las alertas |

El flujo tiene además una rama que cada 5 minutos revisa los incidentes críticos abiertos, para la alerta C3. La comparación distingue cinco situaciones:

| Situación | Acción |
|---|---|
| Primera ejecución | Guarda la línea base |
| Hash igual, sin incidente | No hace nada |
| Hash distinto, sin incidente | Consulta Changes; alerta y, si corresponde, crea el incidente |
| Hash distinto, con incidente abierto | No duplica el incidente |
| Hash igual, con incidente abierto | Cierra el incidente y registra el problema |

Si existe un Change aprobado al detectar la diferencia, se envía una C1 informativa, no se crea incidente, el nuevo hash pasa a ser la línea base y el Change queda aplicado. El flujo se importa y activa con `scripts/n8n-configurar.sh`, junto con los 18 flujos del Proyecto I, para un total de 19.

## 6.3 Alertas

| Alerta | Condición | Marco | Prueba |
|---|---|---|---|
| C1 Cambio en configuración crítica | Hash distinto de la línea base | ISO A.8.9 | 20:47, ticket #7 |
| C2 Cambio sin ticket aprobado | Hash distinto y sin Change aprobado | ISO A.8.32, ITIL cambios | 20:47, ticket #7 |
| C3 SLA vencido | Crítico abierto más de 1 hora | ISO A.5.26, ITIL SLA | 18:20, ticket #6 |

Cada mensaje incluye el tipo, la fecha, el valor detectado, la severidad, la acción sugerida y el número de ticket. Para probar C3 sin esperar una hora se redujo temporalmente el umbral a 1 minuto (`SLA_CRITICO_MIN`) y después se restauró a 60.

![Figura 17. Alertas C1, C2 y aviso de cierre en Telegram, con hora y número de ticket (#7).](../evidencias/p2/capturas/21_telegram_c1_c2_cierre.png){width=10.5cm}

![Figura 18. Alerta C3 en Telegram, con hora y número de ticket (#6).](../evidencias/p2/capturas/22_telegram_c3.png){width=11cm}

![Figura 19. Flujo G1 publicado y conectado, con una ejecución exitosa que envió C1 y C2.](../evidencias/p2/capturas/11a_n8n_ejecucion.png){width=16cm}

# 7. Estudio de caso, auditoría y conclusiones

## 7.1 Escenario

Alguien habilita el acceso remoto directo del administrador en el servidor sin solicitar un cambio. El objetivo es detectarlo, gestionarlo y cerrarlo dentro del SLA crítico de 1 hora. El caso documentado es el incidente #7, del 13 de diciembre de 2026 (hora de Costa Rica). El 12 de diciembre se hizo una primera corrida de verificación (incidentes #1 y #2), que sirvió de base para la auditoría. Las imágenes de la terminal corresponden a una repetición del mismo ciclo a las 21:56 (incidente #8); los hashes son idénticos porque el archivo y el cambio son los mismos.

## 7.2 Los cinco pasos

**Paso 1. Línea base.** Con `PermitRootLogin no`, la línea base registrada es el hash `90c2910a…57be`. El último envío antes del caso, a las 20:32:50, confirmó que el archivo coincidía con ella. La CMDB ya listaba el servidor y los contenedores.

![Figura 20. Línea base: PermitRootLogin no y hash original.](../evidencias/p2/capturas/07_terminal_linea_base.png){width=15cm}

**Paso 2. Cambio no autorizado.** A las 20:47:16 se cambió a `PermitRootLogin yes` y se ejecutó el script, sin ningún Change aprobado en GLPI. La comparación del archivo mostró esa única línea modificada.

![Figura 21. Modificación de PermitRootLogin y hash diferente.](../evidencias/p2/capturas/08_terminal_cambio.png){width=15cm}

**Paso 3. Detección.** El script envió el hash nuevo (`adfa06a9…110f`). N8N detectó la diferencia, no encontró un Change aprobado, creó el incidente #7 a las 20:47:21 con SLA de 1 hora y envió las alertas C1 y C2. Las alertas y el ticket se muestran en las secciones 5.4 y 6.3.

**Paso 4. Remediación.** Se registró el Change #2 con su plan de reversión a las 20:54:06 y se aprobó a las 20:56:38 (sección 5.5). Se restauró `PermitRootLogin no` y se repitió el script a las 20:57:33; el hash volvió a ser igual a la línea base.

![Figura 22. Reversión de la configuración y recuperación del hash original.](../evidencias/p2/capturas/09_terminal_reversion.png){width=15cm}

**Paso 5. Cierre.** A las 20:57:33 N8N cerró el incidente, relacionó el Change y, un segundo después, creó el problema #5 con su causa raíz (sección 5.6). No se disparó C3 porque el cierre ocurrió dentro del plazo.

![Figura 23. Incidente #7 cerrado, con fechas de apertura, resolución y cierre.](../evidencias/p2/capturas/03_ticket7_cerrado.png){width=13.5cm}

![Figura 24. Historial del incidente #7: creación, vínculo con el Change, solución, cierre y vínculo con el problema.](../evidencias/p2/capturas/05a_ticket7_historico.png){width=16cm}

![Figura 25. Historial del Change #2: creación, aprobación, vínculo con el incidente y ejecución.](../evidencias/p2/capturas/05b_change2_historico.png){width=16cm}

## 7.3 Tiempos

| Paso | Hecho | Hora | Desde la apertura del incidente |
|---|---|---|---|
| 1 | Línea base confirmada | 20:32:50 | — |
| 2 | Cambio no autorizado y envío del hash | 20:47:16 | — |
| 3 | Incidente #7; alertas C1 y C2 | 20:47:21 | 0 min 0 s |
| 4 | Change #2 creado | 20:54:06 | 6 min 45 s |
| 4 | Change #2 aprobado | 20:56:38 | 9 min 17 s |
| 5 | Reversión y cierre automático | 20:57:33 | 10 min 12 s |
| 5 | Problema #5 registrado | 20:57:34 | 10 min 13 s |

El incidente se cerró en 10 minutos y 12 segundos, frente a un SLA de 60 minutos. La mayor parte del tiempo se dedicó a crear y aprobar el Change desde la interfaz. El tiempo de detección depende de cuándo se ejecute el script, por lo que con cron dependerá de su frecuencia.

## 7.4 Prueba de la alerta C3

Para no esperar una hora, se bajó el umbral a 1 minuto. El flujo revisa los incidentes cada 5 minutos, así que la alerta puede tardar unos minutos en llegar.

| Fecha | Incidente | Resultado |
|---|---|---|
| 12-dic, 16:40 | #2 | Alerta enviada con antigüedad incorrecta (363 min); origen de NC-02 |
| 12-dic, 16:45 | #2 | Corregido el cálculo, informó 8 min |
| 13-dic, 18:20 | #6 | Alerta correcta (6 min), mostrada en la sección 6.3 |
| 13-dic, 22:10 | #9 | Alerta correcta (5 min), después de la mejora del flujo |

En cada prueba se revirtió el archivo, N8N cerró el incidente y el umbral se restauró a 60 minutos.

## 7.5 Auditoría interna

La auditoría se centró en el proceso y usó como evidencia los tickets, el Change y el SLA registrados en GLPI.

| Verificación | Resultado |
|---|---|
| Incidente automático con hash y SLA de 1 hora | Conforme |
| Change aprobado antes de revertir | Conforme |
| Cierre automático dentro del SLA | Conforme |
| Problema con causa raíz vinculado | Conforme |
| Responsable asignado al incidente | No conforme (NC-01) |
| Exactitud de la alerta C3 | No conforme (NC-02) |

**NC-01. Incidente sin responsable (A.5.26).** El incidente #1 se creó sin solicitante ni técnico asignado. Sin responsable, la respuesta puede quedar sin atender. *Acción correctiva:* el flujo G1 asigna ahora ambos al crear el incidente. Se registró como tarea del ticket #3. Se verificó en el incidente #7, que muestra solicitante y técnico.

**NC-02. Alerta C3 inexacta (A.8.9 / A.5.26).** La fecha de GLPI se interpretaba como UTC y no como hora de Costa Rica. Una alerta errónea resta confianza y puede llevar a escalar sin necesidad. *Acción correctiva:* calcular la antigüedad en la zona America/Costa_Rica y probar C3 con umbral reducido antes de cada entrega. Se registró como tarea del ticket #4 y la siguiente alerta fue correcta.

**Observación.** La misma cuenta solicitó y aprobó el Change. Es aceptable en el laboratorio, pero en la organización debe haber separación de funciones.

El cambio aprobado y el cierre del incidente quedaron documentados en el historial de GLPI. El informe completo está en `05_informe_auditoria`.

![Figura 26. No conformidad NC-01 con su acción correctiva.](../evidencias/p2/capturas/19_nc01.png){width=13cm}

![Figura 27. No conformidad NC-02 con su acción correctiva.](../evidencias/p2/capturas/20_nc02.png){width=13cm}

## 7.6 Limitaciones

- El archivo vigilado es una copia de laboratorio y no el `sshd_config` real.
- El script se ejecutó a mano; en operación debe programarse con cron.
- La línea base se guarda en los datos del flujo de N8N; conviene guardarla en un lugar protegido y versionado.
- N8N usa una cuenta con más permisos de los necesarios.
- La causa raíz del problema se llena con un texto del escenario y debe revisarse en casos reales.

## 7.7 Conclusiones

1. Con GLPI como centro, cada detección se convierte en un registro con responsable, plazo y evidencia, y no solo en un mensaje.
2. La línea base y el Change aprobado permiten distinguir de forma automática un cambio autorizado de uno que no lo es.
3. La automatización reduce los pasos manuales y deja horas exactas, pero debe probarse: el error de zona horaria solo apareció al ejecutar el caso.
4. La auditoría interna fue útil porque encontró fallos del propio proceso y los convirtió en acciones concretas.
5. El siguiente paso es llevar la solución a una operación continua: cron, usuario de servicio con permisos mínimos y aprobadores distintos.
