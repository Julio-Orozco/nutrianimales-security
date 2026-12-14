# Proyecto de Investigación Aplicada II

## Implementación de GLPI para la gestión de servicios de TI (ITSM), configuración (CMDB) y cumplimiento ISO/IEC 27001

**Institución:** LEAD University\
**Curso:** BCD 9220\
**Periodo:** III cuatrimestre 2026\
**Empresa ficticia:** NutriAnimales S.A.\
**Profesor:** MSc. Joshua Vargas Salas\
**Modalidad:** Grupal · 3 semanas\
**Proyecto:** Proyecto II --- continuidad del Proyecto I\
**Entrega y exposición:** 14 de diciembre de 2026\
**Integrantes:**
\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_

**Tecnologías y marcos mencionados:** GLPI, ISO/IEC 27001, ITIL 4, N8N y
Telegram.

------------------------------------------------------------------------

## 1. Contexto y continuidad del proyecto

### 1.1. Proyecto I

El Proyecto I consistió en el monitoreo de PostgreSQL, las alertas de
rendimiento y el envío de notificaciones por Telegram mediante N8N sobre
Docker.

### 1.2. Proyecto II

El Proyecto II consiste en gestionar la infraestructura con una
herramienta formal de ITSM y demostrarlo con evidencia.

  -----------------------------------------------------------------------
  Aspecto                 Proyecto I              Proyecto II
  ----------------------- ----------------------- -----------------------
  Enfoque                 Qué está pasando en mi  Cómo gestiono mi
                          infraestructura         infraestructura
                                                  conforme a un estándar
                                                  y cómo lo demuestro

  Actividad               Monitoreo y alertas     Gobierno, procesos
                                                  ITIL, cumplimiento ISO
                                                  27001 y automatización

  Herramientas            Docker · PostgreSQL ·   GLPI como herramienta
                          N8N · Telegram          central, sobre el stack
                                                  anterior
  -----------------------------------------------------------------------

**Idea central:** La detección ya no basta: hay que gestionar lo
detectado con una herramienta de ITSM y demostrarlo con evidencia.

## 2. Aclaración sobre el Anexo A de ISO/IEC 27001

La norma ISO/IEC 27001:2022 incluye un Anexo A con 93 controles de
seguridad agrupados en cuatro temas. La Declaración de Aplicabilidad
(SoA) es el documento que justifica cuáles controles aplica la empresa y
por qué.

  -----------------------------------------------------------------------
  Tema del Anexo A        Código                  Qué agrupa
  ----------------------- ----------------------- -----------------------
  Organizacional          A.5                     Políticas, roles,
                                                  activos, incidentes,
                                                  continuidad

  Personas                A.6                     Selección, formación,
                                                  acuerdos, teletrabajo

  Físico                  A.7                     Perímetros, equipos,
                                                  cableado, escritorio
                                                  limpio

  Tecnológico             A.8                     Configuración, cambios,
                                                  acceso, criptografía,
                                                  logs
  -----------------------------------------------------------------------

**Alcance de controles:** El proyecto mapea 4 controles del Anexo A, no
los 93. Se eligen 4 porque son los que la infraestructura del curso
puede evidenciar directamente.

## 3. Objetivos

### 3.1. Objetivo general

Implementar GLPI como herramienta de gestión de servicios de TI (ITSM) y
de configuración (CMDB) en NutriAnimales S.A., integrándola con N8N y
Telegram para automatizar la creación y el cierre de incidentes, y
respaldarla con un núcleo documental basado en ISO/IEC 27001 e ITIL 4.

### 3.2. Objetivos específicos

1.  Documentar el contexto, alcance, política y registro de riesgos
    (cláusulas 4, 5 y 6).
2.  Elaborar la Declaración de Aplicabilidad con 4 controles del Anexo
    A.
3.  Implementar en GLPI las prácticas ITIL de incidentes, problemas,
    cambios, configuración y SLA.
4.  Automatizar con N8N la detección de cambios de configuración,
    creación de incidentes y envío de alertas.
5.  Implementar las alertas C1, C2 y C3 en Telegram.
6.  Ejecutar un estudio de caso completo y una auditoría interna básica.

## 4. Herramientas del proyecto

  -------------------------------------------------------------------------
  Herramienta             Rol                     Uso en el proyecto
  ----------------------- ----------------------- -------------------------
  GLPI                    Central                 ITSM y CMDB: incidentes,
                                                  problemas, cambios, SLA y
                                                  API REST.

  Docker + Compose        Infraestructura         Levanta GLPI y el stack
                                                  del Proyecto I con
                                                  `docker compose up -d`.

  N8N                     Automatización          Recibe el JSON, consulta
                                                  y escribe en GLPI y envía
                                                  alertas a Telegram.

  Telegram Bot API        Notificación            Canal de las alertas C1 a
                                                  C3.

  Bash + cron             Soporte                 Calcula el hash SHA-256
                                                  de `sshd_config` y lo
                                                  envía al webhook.
  -------------------------------------------------------------------------

**Detección de cambios:** La detección de cambios de configuración se
hace con el hash de un archivo crítico y se gestiona dentro de GLPI como
un incidente con SLA.

## 5. Flujo general de automatización

El flujo se organiza en cuatro etapas:

1.  **Detecta:** Script + hash.
2.  **Decide:** N8N.
3.  **Gestiona:** GLPI.
4.  **Notifica:** Telegram.

### 5.1. Secuencia completa

1.  El script calcula el SHA-256 de `sshd_config` y lo envía a N8N.
2.  N8N compara contra la línea base guardada.
3.  Si el hash cambió, N8N consulta a GLPI si existe un ticket de cambio
    aprobado.
4.  Si no hay cambio aprobado, se disparan las alertas C1 y C2 en
    Telegram.
5.  N8N crea el incidente en GLPI con SLA crítico de 1 hora.
6.  El equipo aprueba un cambio, revierte la configuración y vuelve a
    correr el script.
7.  Cuando el hash vuelve a la línea base, N8N cierra el incidente.
8.  Si el incidente crítico lleva más de 1 hora abierto, se dispara la
    alerta C3.

## 6. Alertas C1, C2 y C3

  -----------------------------------------------------------------------------
  Alerta         Nombre          Qué detecta     Norma / marco   Umbral
  -------------- --------------- --------------- --------------- --------------
  C1             Cambio en       El hash SHA-256 ISO A.8.9 ·     Hash distinto
                 configuración   de              configuración   del baseline
                 crítica         `sshd_config`                   registrado
                                 difiere de la                   
                                 línea base                      

  C2             Cambio sin      El cambio de    ISO A.8.32 ·    Hash
                 ticket aprobado hash no tiene   ITIL cambios    distinto + sin
                                 un Change                       Change
                                 aprobado en                     aprobado
                                 GLPI                            

  C3             SLA vencido     Incidente       ISO A.5.26 ·    Crítico
                                 crítico abierto ITIL SLA        abierto mayor
                                 por más de 1                    a 1 hora
                                 hora                            
  -----------------------------------------------------------------------------

Cada alerta se envía a Telegram con:

-   Tipo.
-   Fecha.
-   Valor detectado.
-   Severidad.
-   Acción sugerida.
-   Número de ticket, cuando exista.

## 7. Requerimiento 1: núcleo documental del SGSI

### 7.1. Qué hacer

1.  Redactar el documento base del SGSI con:
    -   Alcance.
    -   Partes interesadas.
    -   Requisito legal (Ley 8968).
    -   Política general.
2.  Redactar la política de control de cambios (quién aprueba y cómo se
    registra).
3.  Elaborar un registro de al menos 4 riesgos con:
    -   Probabilidad.
    -   Impacto.
    -   Nivel.
    -   Tratamiento.

### 7.2. Qué entregar

-   `docs/01_documento_base.docx`
-   `docs/02_politica_cambios.docx`
-   `docs/03_registro_riesgos.xlsx`
-   Un párrafo en el informe explicando cómo se relacionan con las
    cláusulas 4, 5 y 6.

### 7.3. Extensión sugerida

-   Documento base: de 3 a 5 páginas.
-   Política de cambios: 1 página.
-   Registro de riesgos: formato tabla de 4 a 6 filas.

## 8. Requerimiento 2: Declaración de Aplicabilidad y los 4 controles

### 8.1. Qué hacer

1.  Elaborar la SoA con **exactamente 4 controles** del Anexo A
    indicados en la tabla siguiente.
2.  Para cada control, justificar:
    -   Por qué aplica.
    -   Cómo se implementa.
    -   Dónde está la evidencia.

### 8.2. Los 4 controles del Anexo A que se deben mapear

  -----------------------------------------------------------------------
  Código                  Nombre                  Evidencia en el
                                                  proyecto
  ----------------------- ----------------------- -----------------------
  A.5.9                   Inventario de activos   CMDB en GLPI con
                                                  servidor y contenedores
                                                  del stack

  A.5.26                  Respuesta a incidentes  Incidentes automáticos
                          de seguridad            con SLA y respuesta
                                                  documentada

  A.8.9                   Gestión de la           Línea base del hash de
                          configuración           `sshd_config` y
                                                  detección de cambios
                                                  (alerta C1)

  A.8.32                  Gestión de cambios      Ticket de cambio
                                                  aprobado antes de
                                                  modificar la
                                                  configuración (alerta
                                                  C2)
  -----------------------------------------------------------------------

### 8.3. Qué entregar

-   `docs/04_SoA.xlsx` con 4 filas: código, nombre, justificación y
    evidencia.
-   Sección de 1 a 2 páginas en el informe con la tabla de la SoA.
-   Captura del control reflejado en GLPI (CMDB, ticket, cambio o SLA).

## 9. Requerimiento 3: ITIL 4 implementado en GLPI

### 9.1. Qué hacer

1.  Desplegar GLPI con Docker y configurar la API REST con token en
    `.env`.
2.  Cargar en la CMDB el servidor y los contenedores del stack.
3.  Definir el SLA crítico de 1 hora y los SLA de otras severidades.
4.  Implementar **al menos 3 prácticas ITIL de las 5** de la tabla
    siguiente.

### 9.2. Prácticas ITIL e implementación

  -----------------------------------------------------------------------
  Práctica ITIL                       Implementación en GLPI
  ----------------------------------- -----------------------------------
  Gestión de incidentes               N8N crea y cierra el incidente
                                      automáticamente

  Gestión de problemas                Registro con causa raíz vinculado
                                      al incidente

  Habilitación de cambios             Ticket aprobado antes de tocar la
                                      configuración

  Gestión de la configuración         CMDB con servidor y contenedores
                                      del stack

  Gestión de niveles de servicio      SLA crítico de 1 hora + alerta C3
  -----------------------------------------------------------------------

### 9.3. Qué entregar

-   GLPI accesible con CMDB cargada.
-   Capturas de:
    -   Incidente automático.
    -   SLA.
    -   Problema con causa raíz.
    -   Cambio aprobado.
-   Sección de 2 a 3 páginas en el informe con las prácticas
    implementadas.

## 10. Elementos que deben verse en GLPI durante la exposición

Esta es la lista de elementos que deben estar visibles y configurados
dentro de GLPI al momento de la exposición. Cada elemento debe poder
mostrarse al docente en pantalla.

  -----------------------------------------------------------------------
  Módulo de GLPI          Qué debe verse          Cómo se demuestra
  ----------------------- ----------------------- -----------------------
  CMDB / Activos          El servidor del stack   Abrir un activo y
                          registrado como activo, mostrar la pestaña de
                          los contenedores        relaciones y
                          vinculados como         componentes.
                          componentes y la        
                          relación entre ellos.   

  Incidentes              Un ticket creado        Abrir el ticket y
                          automáticamente por N8N mostrar la pestaña de
                          con: título,            SLA y el historial de
                          descripción con el hash acciones.
                          detectado, severidad    
                          crítica, SLA asignado y 
                          fecha de apertura.      

  SLA                     Un SLA crítico          Ir a Configuración →
                          configurado en 1 hora,  SLA y luego verlo
                          con estados visibles    reflejado en el ticket.
                          (pendiente, en curso,   
                          vencido).               

  Problemas               Un problema vinculado   Abrir el problema y
                          al incidente, con causa mostrar la pestaña de
                          raíz documentada y      vinculación al
                          descripción del         incidente.
                          análisis.               

  Cambios                 Un ticket de cambio     Abrir el cambio y
                          aprobado, con:          mostrar la pestaña de
                          aprobador, fecha de     aprobaciones.
                          aprobación, plan de     
                          reversión y estado      
                          "ejecutado".            

  Historial del ticket    La traza completa:      Abrir el incidente y
                          creación automática,    bajar por la línea de
                          aprobación del cambio,  tiempo.
                          reversión y cierre      
                          automático, con marcas  
                          de tiempo.              

  API REST                Token activo en la      Mostrar Configuración →
                          configuración de GLPI,  API y la interfaz de
                          con permisos sobre      usuario del token.
                          Ticket, Change y        
                          Problem.                
  -----------------------------------------------------------------------

**Regla de oro:** Si un elemento no se puede mostrar en la pantalla de
GLPI durante la exposición, no cuenta como entregado.

## 11. Verificación de la herramienta: recorrido durante la exposición

Este recorrido se hace de principio a fin, en ese orden, durante la
exposición. Cada paso confirma que la pieza correspondiente está visible
en GLPI.

1.  **Abrir GLPI:** entrar con el usuario del grupo y verificar que el
    dashboard carga sin errores.
2.  **Revisar la CMDB:** comprobar que el servidor y los contenedores
    aparecen con sus relaciones.
3.  **Revisar el SLA:** confirmar que el SLA crítico está en 1 hora y
    que se aplica a la categoría del incidente.
4.  **Ejecutar el script:** simular un cambio en `sshd_config`; esperar
    la alerta en Telegram.
5.  **Verificar el incidente automático:** el ticket debe aparecer en
    GLPI con SLA crítico y descripción con el hash.
6.  **Verificar la alerta C2:** GLPI debe mostrar que no existe un
    Change aprobado para ese cambio.
7.  **Crear y aprobar el Change:** hacerlo desde la interfaz de GLPI y
    revisar que queda con estado "aprobado".
8.  **Revertir la configuración:** volver a ejecutar el script para que
    el hash regrese a la línea base.
9.  **Verificar el cierre automático:** el incidente debe pasar a estado
    "cerrado" y mostrar en el historial el cierre hecho por N8N.
10. **Verificar el problema:** debe existir un registro de problema
    vinculado al incidente, con causa raíz.
11. **Verificar C3:** dejar un incidente crítico abierto más de 1 hora,
    o bajar el umbral temporalmente, y confirmar la alerta en Telegram.
12. **Cierre del recorrido:** mostrar la línea de tiempo del incidente
    con todas las acciones (creación, aprobación, reversión y cierre) y
    sus horas.

## 12. Requerimiento 4: automatización con N8N y alertas C1 a C3

### 12.1. Qué hacer

1.  Crear un script Bash que calcule el SHA-256 de `sshd_config` y envíe
    un JSON a N8N.
2.  Programar el script con cron o ejecutarlo manualmente para las
    pruebas.
3.  Construir el flujo de N8N con 4 nodos:
    -   Webhook.
    -   Comparación de hash.
    -   HTTP a GLPI.
    -   Telegram.
4.  Implementar las 3 alertas C1, C2 y C3.

### 12.2. Formato del JSON que envía el script a N8N

``` json
{
  "hash_sshd": "<sha256 de sshd_config>",
  "timestamp": "2026-12-10T10:00:00Z",
  "host": "nutrianimales-srv01"
}
```

### 12.3. Qué entregar

-   `script/hash_sshd.sh` funcionando.
-   `n8n_workflow.json` exportado.
-   Capturas de Telegram con las 3 alertas (con hora y número de
    ticket).
-   Sección de 2 a 3 páginas en el informe con el flujo y las capturas.

## 13. Requerimiento 5: estudio de caso, ciclo completo en 5 pasos

### 13.1. Qué hacer

1.  Ejecutar el ciclo completo de remediación, de principio a fin.
2.  Documentar cada paso con captura y hora.
3.  Verificar que el incidente se cierra dentro de la hora del SLA.

### 13.2. Los 5 pasos del estudio de caso

  --------------------------------------------------------------------------
                           N.º Qué ocurre              Evidencia
  ---------------------------- ----------------------- ---------------------
                             1 **Línea base:** el      Hash inicial y
                               script registra el hash captura de CMDB
                               de `sshd_config`; la    
                               CMDB lista servidor y   
                               contenedores.           

                             2 **Cambio no             Captura del cambio
                               autorizado:** se        
                               modifica                
                               `PermitRootLogin yes`   
                               sin Change en GLPI.     

                             3 **Detección:** N8N      Alertas y ticket
                               detecta el hash         
                               distinto, dispara C1 y  
                               C2 en Telegram y crea   
                               el incidente con SLA de 
                               1 hora.                 

                             4 **Remediación:** se     Change aprobado y
                               crea y aprueba un       hash recuperado
                               Change, se revierte la  
                               configuración y se      
                               repite el script.       

                             5 **Cierre:** N8N cierra  Incidente cerrado y
                               el incidente y se       problema registrado
                               registra el problema    
                               con causa raíz. Si pasa 
                               más de 1 hora, se       
                               dispara C3.             
  --------------------------------------------------------------------------

### 13.3. Qué entregar

-   Sección de 3 a 4 páginas en el informe con los 5 pasos.
-   Capturas de:
    -   Línea base.
    -   Cambio.
    -   Alertas en Telegram.
    -   Ticket en GLPI.
    -   Cambio aprobado.
    -   Cierre.
-   Tabla resumen con los tiempos de cada paso.

## 14. Requerimiento 6: auditoría interna básica

### 14.1. Qué hacer

1.  Revisar el ciclo del estudio de caso y registrar **2 hallazgos como
    no conformidad** en GLPI.
2.  Para cada no conformidad, proponer una acción correctiva y
    registrarla en GLPI.
3.  Verificar que el cambio aprobado y el cierre del incidente quedaron
    documentados.

### 14.2. Qué entregar

-   `docs/05_informe_auditoria.docx` con 2 no conformidades.
-   Capturas de las 2 no conformidades registradas en GLPI con su acción
    correctiva.
-   Sección de 1 a 2 páginas en el informe con la auditoría.

**Enfoque de la auditoría:** La auditoría se enfoca en el proceso: se
revisan los tickets, cambios y SLA registrados en GLPI como evidencia
del estudio de caso.

## 15. Entregables finales y estructura

### 15.1. ZIP del proyecto

El ZIP debe incluir:

-   `docker-compose.yml` con GLPI.
-   `.env.example` sin valores reales.
-   `n8n_workflow.json`.
-   `script/hash_sshd.sh`.
-   `docs/`: documento base, riesgos, SoA y auditoría.
-   `README` con pasos de instalación.

### 15.2. Informe técnico de 7 secciones

1.  Portada.
2.  Contexto y alcance.
3.  SGSI: documento base y riesgos.
4.  SoA con los 4 controles.
5.  ITIL 4 en GLPI.
6.  Automatización y alertas C1 a C3.
7.  Estudio de caso, auditoría y conclusiones.

## 16. Cronograma de trabajo

  ------------------------------------------------------------------------
                        Semana Actividades           Entregable
  ---------------------------- --------------------- ---------------------
                             1 GLPI en Docker, CMDB, GLPI operando y
                               SLA, tokens de API;   documentos base
                               documento base y      
                               riesgos               

                             2 Script de hash, flujo Automatización de
                               N8N, alertas C1 a C3  punta a punta
                               e incidente           
                               automático            

                             3 Estudio de caso, SoA, Informe, ZIP y
                               auditoría interna,    exposición
                               informe y ensayo      
  ------------------------------------------------------------------------

## 17. Rúbrica de evaluación

  ------------------------------------------------------------------------
  Criterio                                      Peso Nivel excelente
  --------------------- ---------------------------- ---------------------
  Documentación del                              25% Documento base, 4 o
  SGSI                                               más riesgos, SoA con
                                                     los 4 controles
                                                     justificados y
                                                     auditoría con 2 no
                                                     conformidades

  ITIL 4 en GLPI                                 25% CMDB, incidentes,
                                                     problemas, cambios y
                                                     SLA; creación y
                                                     cierre automáticos

  Alertas C1 a C3                                20% Las 3 alertas con
                                                     evidencia en Telegram
                                                     con hora y número de
                                                     ticket

  Estudio de caso                                30% Los 5 pasos con
                                                     evidencia, incluido
                                                     el cierre automático
                                                     dentro del SLA
  ------------------------------------------------------------------------

### 17.1. Alcance de la exposición en vivo

La exposición en vivo cubre:

-   ITIL en GLPI.
-   Alertas C1 a C3.
-   Estudio de caso.

La documentación del SGSI se evalúa con el informe y el ZIP.

## 18. Cierre del proyecto

**Idea de cierre:** Detecta, decide, gestiona y notifica.

Todo gira alrededor de GLPI. Esa es la herramienta central del Proyecto
II.

  -----------------------------------------------------------------------
  Entrega                 Formato                 Docente
  ----------------------- ----------------------- -----------------------
  14 de diciembre de 2026 ZIP, informe y          MSc. Joshua Vargas
                          exposición              Salas

  -----------------------------------------------------------------------

------------------------------------------------------------------------

## Nota sobre el contenido

Este documento organiza en formato Markdown las instrucciones contenidas
en las 18 páginas del archivo **"Proyecto II --- Implementación de GLPI
· Lead University.pdf"**. Se conservaron los requisitos, nombres de
entregables, cantidades, controles, secuencias, evidencias, extensiones
sugeridas, fechas y criterios de evaluación indicados en el material. No
se añadieron requisitos externos.
