# Guía de exposición — Proyecto II (GLPI)

**Esta es la única guía que necesitas para la exposición.** La otra (`GUIA_DEMO_EN_VIVO.md`) es del Proyecto I: el profesor no la pide para esta entrega.

## La historia en 5 líneas

1. Tenemos un archivo que dice quién puede entrar al servidor.
2. Alguien lo cambia sin pedir permiso.
3. El sistema se da cuenta, avisa por Telegram y abre un caso en GLPI con una hora de plazo.
4. Pedimos permiso (un "cambio"), lo aprobamos y devolvemos el archivo a como estaba.
5. El sistema cierra el caso solo y anota por qué pasó.

## Qué abrir

Solo **una** terminal de WSL (Ubuntu). No necesitas la segunda ni `sudo`.

| Dónde | Para qué | Cómo entrar |
|---|---|---|
| **Terminal WSL** | Los comandos (cajas grises) | Abre Ubuntu |
| **Navegador: GLPI** | Ver los casos | http://127.0.0.1:8081 — usuario `glpi` (no es un correo) |
| **Navegador: N8N** | Mostrar el flujo | https://localhost:8443 — el correo y clave de N8N |
| **Telegram** | Ver las alertas | El chat del bot de siempre |

Para ver las claves (hazlo **antes** de proyectar):

```bash
cd ~/nutrianimales-seguridad && grep -E '^(GLPI_ADMIN_PASSWORD|N8N_OWNER_EMAIL|N8N_OWNER_PASSWORD)=' .env
```

La clave de GLPI es lo que aparece después de `GLPI_ADMIN_PASSWORD=`.

## Antes de empezar: dejar todo limpio

Hazlo antes de cada ensayo y antes de la clase. Es normal que lleguen avisos a Telegram.

```bash
cd ~/nutrianimales-seguridad && docker compose up -d --wait
```

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' lab/sshd_config && sed -i 's/^SLA_CRITICO_MIN=.*/SLA_CRITICO_MIN=60/' .env && bash scripts/n8n-configurar.sh && bash scripts/hash_sshd.sh
```

Termina bien si ves `Flujos Nutri activos: 19 / 19`. Después mira dos cosas en GLPI:

1. **Soporte → Solicitudes:** ningún caso "C1/C2" abierto (NC-01 y NC-02 sí se quedan).
2. **Soporte → Cambios:** todos los cambios en estado **Aplicado**. Si hay uno aprobado sin aplicar, la próxima vez **solo llegará C1**. Para arreglarlo: abre el cambio → flechita **▾** junto a **Responder** → **Añadir una solución** → escribe `Cambio cerrado` → **+ Añadir**.

## Cómo moverte en GLPI

- El **menú** está a la izquierda. Si la ventana es angosta, se esconde en el botón **☰** de arriba.
- Dentro de un caso hay tres zonas: **pestañas** a la izquierda, **conversación** en el centro y **datos** a la derecha (baja con la rueda del ratón para ver más).
- Nombres que cambian en español: ticket = **Solicitud**, SLA = **ANS**, Change = **Cambio**, ejecutado = **Aplicado**.
- GLPI recuerda la última pestaña que abriste. Si no ves lo que dice la guía, haz clic en la **primera pestaña** de la izquierda.
- Si sale **"Confirmation required"**, escribe otra vez la clave de GLPI y pulsa **Verificar**. Es normal al entrar a Configuración. Hazlo antes de proyectar.

---

# La exposición

## 1. Encender (Terminal)

```bash
cd ~/nutrianimales-seguridad && docker compose up -d --wait && docker compose ps
```

**Verás:** una lista de 7 programas "Up". **Di:** "Con un comando levantamos todo: lo del primer proyecto y ahora GLPI." Si N8N muestra error 502, espera un minuto.

## 2. Entrar a GLPI (Navegador)

Abre http://127.0.0.1:8081, usuario `glpi` y su clave.

**Di:** "Antes solo recibíamos avisos. Ahora además cada problema tiene un caso, un responsable y un plazo."

## 3. El inventario (Navegador)

Menú **Activos → Ordenadores** → clic en **nutrianimales-srv01** → pestaña **Appliances** (izquierda).
Directo: http://127.0.0.1:8081/front/computer.form.php?id=1

**Verás:** el servidor y sus 7 programas. **Di:** "Aquí está anotado lo que tenemos. No se puede cuidar lo que no se conoce."

## 4. El plazo (Navegador)

Menú **Configuración → Niveles de servicio** → clic en **SLM NutriAnimales** → pestaña **ANS** → clic en **SLA Crítico 1h**.
Directo: http://127.0.0.1:8081/front/slm.form.php?id=1

**Verás:** cuatro plazos (1, 4, 8 y 24 horas). **Di:** "Un SLA es el tiempo máximo para resolver algo. Si es crítico, una hora."

## 5. La conexión (Navegador)

Menú **Configuración → General** → pestaña **API** → baja hasta el final, donde aparece **docker-network (n8n)**.
Directo: http://127.0.0.1:8081/front/config.form.php

**Di:** "Por aquí N8N habla con GLPI, con claves que no se publican." No pulses el ojo 👁 del token.

## 6. El flujo (Navegador)

Abre https://localhost:8443/workflow/nutriG1glpi00001 y luego la pestaña **Executions** (arriba, al centro).

**Verás:** arriba a la derecha **Published**, y en la lista ejecuciones con **Succeeded**. **Di:** "Detecta, decide, gestiona y avisa."

## 7. Alguien cambia la configuración (Terminal)

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' lab/sshd_config && bash scripts/hash_sshd.sh
```

**Verás:** `Workflow was started`, y en Telegram llegan **dos** alertas: C1 ("el archivo cambió") y C2 ("nadie dio permiso").

**Di:** "Se habilitó la entrada como administrador sin autorización. El sistema saca una huella del archivo; si cambia una letra, cambia la huella. Usamos una copia de práctica para no dañar el equipo."

## 8. El caso se creó solo (Navegador)

Menú **Soporte → Solicitudes** → clic en el caso **más nuevo** (número más alto) que empieza con "C1/C2".
Directo: http://127.0.0.1:8081/front/ticket.php

Muestra, en este orden:

1. **Centro:** la descripción con las dos huellas (la detectada y la base).
2. **Derecha, arriba:** fecha de apertura y prioridad **Muy alta**.
3. **Derecha, más abajo, sección "Niveles de servicio":** el plazo **TTR** con **SLA Crítico 1h**.
4. **Izquierda, pestaña "Histórico":** todo lo ocurrido con su hora.

**Di:** "Nadie escribió este caso: se creó solo."

## 9. Nadie había dado permiso (Navegador)

Menú **Soporte → Cambios**. Directo: http://127.0.0.1:8081/front/change.php

**Verás:** solo cambios viejos, ya **Aplicados**. **Di:** "No hay ningún permiso para esto; por eso llegó la segunda alerta."

## 10. Pedir y aprobar el permiso (Navegador)

**Este paso va ANTES del 11.** Son tres partes.

**A. Crear el cambio**

1. Menú **Soporte → Cambios** → botón amarillo **+** (o **+ Añadir**) de arriba. Directo: http://127.0.0.1:8081/front/change.form.php
2. **Título:** `Revertir PermitRootLogin en sshd_config`
3. **Descripción:** `Volver a PermitRootLogin no. Plan de reversión: restaurar la copia anterior.`
4. Panel derecho, **Categoría:** elige `Seguridad - Cambio de configuración`.
5. *(Opcional)* Panel derecho, más abajo, sección **Planes** → **Plan de copia de seguridad**: `Restaurar la copia anterior de sshd_config`.
6. Botón amarillo **+ Añadir** (abajo a la derecha).

**B. Pedir la aprobación** (ya dentro del cambio)

1. Abajo, junto al botón amarillo **Responder**, pulsa la **flechita ▾**.
2. Elige **Solicitar aprobación**.
3. En **Aprobador** elige `Usuario`, y en la lista que aparece al lado elige `glpi`.
4. Pulsa **+ Añadir**.

![Formulario para pedir la aprobación](../evidencias/p2/capturas/g_solicitar.png)

**C. Aprobar**

1. En la conversación del centro, baja hasta la solicitud de aprobación.
2. Pulsa el botón verde **Aprobar**.

![Botón Aprobar](../evidencias/p2/capturas/g_aprobar.png)

**Está bien hecho si** en el panel derecho dice **Aprobación: ✓ Concedido**. El **Estado** puede seguir en "Nuevo": **no lo cambies**.

**Di:** "Queda escrito quién lo aprobó, cuándo y cómo se deshace."

## 11. Arreglar el archivo (Terminal)

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' lab/sshd_config && bash scripts/hash_sshd.sh
```

**Verás:** en Telegram, "Incidente cerrado automáticamente". Espera unos 10 segundos y recarga GLPI (F5):

- **Soporte → Solicitudes:** el caso está **Cerrado**. Si no aparece en la lista, es porque la lista oculta los cerrados; entra con su número: `http://127.0.0.1:8081/front/ticket.form.php?id=NÚMERO`
- **Soporte → Cambios → tu cambio:** Estado **Aplicado**, y en el centro la solución escrita por N8N.

**No tienes que escribir ninguna solución:** ahora lo hace el sistema.

**Di:** "La huella volvió a la normal. El sistema cerró el caso y marcó el cambio como ejecutado."

## 12. Por qué pasó (Navegador)

Menú **Soporte → Problemas** → clic en el más nuevo ("Causa raíz…"). Directo: http://127.0.0.1:8081/front/problem.php

En el panel derecho baja hasta la sección **Análisis**: ahí están **Impactos**, **Causas** y **Síntomas**. En la pestaña **Solicitudes** (izquierda) está el caso relacionado.

**Di:** "El caso cuenta lo que pasó; el problema explica la causa para que no se repita."

## 13. La alerta de "se pasó el tiempo" (C3)

No vamos a esperar una hora: bajamos el plazo a 1 minuto. Primer comando (espera a que termine):

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^SLA_CRITICO_MIN=.*/SLA_CRITICO_MIN=1/' .env && bash scripts/n8n-configurar.sh
```

Segundo comando:

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' lab/sshd_config && bash scripts/hash_sshd.sh
```

Primero llegan C1 y C2. Si **solo llega C1**, hay un cambio aprobado sin aplicar: mira "Si algo falla". **La C3 tarda hasta 6 minutos**, porque el sistema revisa cada 5. No cierres nada todavía; mientras, haz el paso 14.

**Di:** "Bajamos el plazo solo para mostrarlo; en la vida real es una hora."

**Cuando llegue la C3**, deja todo como estaba:

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' lab/sshd_config && bash scripts/hash_sshd.sh && sed -i 's/^SLA_CRITICO_MIN=.*/SLA_CRITICO_MIN=60/' .env && bash scripts/n8n-configurar.sh
```

## 14. Revisión interna (Navegador)

Menú **Soporte → Solicitudes** → abre **NC-01** y luego **NC-02**. La corrección es el cuadro amarillo (tarea) del centro.

**Di:** "Revisamos nuestro trabajo y hallamos dos fallos: un caso sin responsable y una alerta que calculaba mal el tiempo. Los anotamos con su corrección."

## 15. Cierre (Navegador)

Vuelve al caso del paso 8 y abre su pestaña **Histórico**.

**Di:** "Detecta, decide, gestiona y avisa. Y queda prueba de todo, con su hora."

## 16. Apagar (Terminal)

```bash
cd ~/nutrianimales-seguridad && docker compose stop
```

Nunca uses `down -v`: borra los datos.

## Si algo falla

| Qué pasa | Qué hacer |
|---|---|
| **Llega C1 pero no C2 ni C3** | Había un cambio aprobado sin aplicar: el sistema creyó que tenías permiso y tomó el archivo cambiado como el normal. Arréglalo así: haz el **paso 10** completo (crear y aprobar un cambio) y después el **paso 11**. Llega otra C1 y todo vuelve a la normalidad. Luego repite desde el paso 7. |
| No llega ninguna alerta | El archivo ya estaba cambiado. Haz "Antes de empezar: dejar todo limpio" y repite el paso 7. |
| No aparece el botón Aprobar | En Aprobador no quedó elegido `glpi`. Repite la parte B del paso 10. |
| Hice el paso 11 antes de aprobar | El caso se cierra sin cambio relacionado. Repite desde el paso 7. Si después aprobaste ese cambio, añádele una solución primero. |
| N8N muestra 502 | Esperar un minuto. |
| No llega C3 | Esperar 6 minutos. Revisa que el caso siga abierto. |
| Docker menciona la red `nutrianimales-seguridad_nutrianimales-net` | `docker network rm nutrianimales-seguridad_nutrianimales-net` y vuelve a encender. |
