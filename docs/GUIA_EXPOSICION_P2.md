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

Termina bien si ves `Flujos Nutri activos: 19 / 19`. En GLPI no debe quedar abierto ningún caso "C1/C2" (los NC-01 y NC-02 sí se quedan).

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

Abre http://127.0.0.1:8081/front/computer.form.php?id=1 y busca la pestaña **Appliances** (o "Aplicaciones") a la izquierda.

**Verás:** el servidor y sus 7 programas. **Di:** "Aquí está anotado lo que tenemos. No se puede cuidar lo que no se conoce."

## 4. El plazo (Navegador)

Abre http://127.0.0.1:8081/front/slm.form.php?id=1 y entra a los SLA.

**Di:** "Un SLA es el tiempo máximo para resolver algo. Si es crítico, una hora."

## 5. La conexión (Navegador)

Abre http://127.0.0.1:8081/front/config.form.php y entra a la pestaña **API**.

**Di:** "Por aquí N8N habla con GLPI, con claves que no se publican." No muestres las claves completas.

## 6. El flujo (Navegador)

Abre https://localhost:8443/workflow/nutriG1glpi00001

**Di:** "Detecta, decide, gestiona y avisa."

## 7. Alguien cambia la configuración (Terminal)

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' lab/sshd_config && bash scripts/hash_sshd.sh
```

**Verás:** `Workflow was started`, y en Telegram llegan **dos** alertas: C1 ("el archivo cambió") y C2 ("nadie dio permiso").

**Di:** "Se habilitó la entrada como administrador sin autorización. El sistema saca una huella del archivo; si cambia una letra, cambia la huella. Usamos una copia de práctica para no dañar el equipo."

## 8. El caso se creó solo (Navegador)

Abre http://127.0.0.1:8081/front/ticket.php y entra al caso **más nuevo** que empieza con "C1/C2".

**Verás:** la huella en la descripción, prioridad muy alta, la fecha límite (1 hora) y el historial. **Di:** "Nadie escribió este caso: se creó solo."

## 9. Nadie había dado permiso (Navegador)

Abre http://127.0.0.1:8081/front/change.php

**Verás:** no hay un cambio nuevo para esto. **Di:** "Por eso llegó la segunda alerta."

## 10. Pedir y aprobar el permiso (Navegador)

**Este paso va ANTES del 11.**

1. Abre http://127.0.0.1:8081/front/change.form.php
2. Título: `Revertir PermitRootLogin en sshd_config`
3. Categoría: `Seguridad - Cambio de configuración`
4. Descripción: `Volver a PermitRootLogin no. Plan de reversión: restaurar la copia anterior.`
5. Botón **Añadir**.
6. Dentro del cambio, pestaña **Aprobaciones**: pide la aprobación al usuario `glpi`, y luego pulsa **Aprobar**.
7. Si no encuentras cómo aprobar, cambia el **Estado** a `Aceptado` y guarda.

**Di:** "Queda escrito quién lo aprobó, cuándo y cómo se deshace."

## 11. Arreglar el archivo (Terminal)

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' lab/sshd_config && bash scripts/hash_sshd.sh
```

**Verás:** en Telegram, "Incidente cerrado automáticamente". En GLPI, recarga el caso: está **Cerrado**.

**Di:** "La huella volvió a la normal y el sistema cerró el caso solo."

Después, abre tu cambio y agrégale una **Solución** ("Cambio ejecutado") para que quede Resuelto. Si no, la próxima vez no saldrá la alerta C2.

## 12. Por qué pasó (Navegador)

Abre http://127.0.0.1:8081/front/problem.php y entra al más nuevo.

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

Primero llegan C1 y C2. **La C3 tarda hasta 6 minutos**, porque el sistema revisa cada 5. No cierres nada todavía; mientras, haz el paso 14.

**Di:** "Bajamos el plazo solo para mostrarlo; en la vida real es una hora."

**Cuando llegue la C3**, deja todo como estaba:

```bash
cd ~/nutrianimales-seguridad && sed -i 's/^PermitRootLogin yes/PermitRootLogin no/' lab/sshd_config && bash scripts/hash_sshd.sh && sed -i 's/^SLA_CRITICO_MIN=.*/SLA_CRITICO_MIN=60/' .env && bash scripts/n8n-configurar.sh
```

## 14. Revisión interna (Navegador)

En http://127.0.0.1:8081/front/ticket.php abre **NC-01** y **NC-02** y muestra su tarea.

**Di:** "Revisamos nuestro trabajo y hallamos dos fallos: un caso sin responsable y una alerta que calculaba mal el tiempo. Los anotamos con su corrección."

## 15. Cierre (Navegador)

Vuelve al caso del paso 8 y baja por su historial.

**Di:** "Detecta, decide, gestiona y avisa. Y queda prueba de todo, con su hora."

## 16. Apagar (Terminal)

```bash
cd ~/nutrianimales-seguridad && docker compose stop
```

Nunca uses `down -v`: borra los datos.

## Si algo falla

| Qué pasa | Qué hacer |
|---|---|
| No llegan C1 y C2 | Haz "Antes de empezar: dejar todo limpio" y revisa que el cambio anterior esté Resuelto. |
| N8N muestra 502 | Esperar un minuto. |
| No llega C3 | Esperar 6 minutos. Revisa que el caso siga abierto. |
| Docker menciona la red `nutrianimales-seguridad_nutrianimales-net` | `docker network rm nutrianimales-seguridad_nutrianimales-net` y vuelve a encender. |
