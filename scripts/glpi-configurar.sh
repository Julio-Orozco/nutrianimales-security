#!/usr/bin/env bash
# Configura GLPI por API REST (idempotente): SLM/SLA, categoría ITIL, CMDB (servidor + contenedores)
# y regla que asigna el SLA crítico a la categoría. Requiere GLPI_APP_TOKEN / GLPI_USER_TOKEN en .env.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a
B=${GLPI_API_BASE:-http://127.0.0.1:${GLPI_PORT:-8081}/apirest.php}
S=$(curl -s -H "App-Token: $GLPI_APP_TOKEN" -H "Authorization: user_token $GLPI_USER_TOKEN" "$B/initSession" | jq -r .session_token)
trap 'curl -s -H "App-Token: $GLPI_APP_TOKEN" -H "Session-Token: $S" "$B/killSession" >/dev/null' EXIT
api() { local m=$1 p=$2; shift 2; curl -s -X "$m" -H "App-Token: $GLPI_APP_TOKEN" -H "Session-Token: $S" -H 'Content-Type: application/json' "$@" "$B/$p"; }
# crear_si_no_existe <Itemtype> <nombre> <json input>  -> imprime id
crear() {
  local t=$1 n=$2 j=$3 id
  id=$(api GET "$t?range=0-200&is_deleted=0" | jq -r --arg n "$n" 'if type=="array" then (.[]|select(.name==$n)|.id) else empty end' | head -1)
  if [ -z "$id" ]; then id=$(api POST "$t" -d "{\"input\":$j}" | jq -r '.id // empty'); echo "  + $t '$n' creado (id $id)" >&2
  else echo "  = $t '$n' ya existe (id $id)" >&2; fi
  echo "$id"
}

echo "==> SLM y SLA (SLA crítico de 1 hora)"
SLM=$(crear SLM "SLM NutriAnimales" '{"name":"SLM NutriAnimales","comment":"Acuerdos de nivel de servicio por severidad","use_ticket_calendar":1}')
SLA_C=$(crear SLA "SLA Crítico 1h"  "{\"name\":\"SLA Crítico 1h\",\"slms_id\":$SLM,\"type\":0,\"number_time\":1,\"definition_time\":\"hour\"}")
SLA_A=$(crear SLA "SLA Alto 4h"     "{\"name\":\"SLA Alto 4h\",\"slms_id\":$SLM,\"type\":0,\"number_time\":4,\"definition_time\":\"hour\"}")
SLA_M=$(crear SLA "SLA Medio 8h"    "{\"name\":\"SLA Medio 8h\",\"slms_id\":$SLM,\"type\":0,\"number_time\":8,\"definition_time\":\"hour\"}")
SLA_B=$(crear SLA "SLA Bajo 24h"    "{\"name\":\"SLA Bajo 24h\",\"slms_id\":$SLM,\"type\":0,\"number_time\":24,\"definition_time\":\"hour\"}")

echo "==> Categoría ITIL"
CAT=$(crear ITILCategory "Seguridad - Cambio de configuración" '{"name":"Seguridad - Cambio de configuración","is_incident":1,"is_problem":1,"is_change":1,"comment":"Cambio detectado en archivo crítico (sshd_config)"}')

echo "==> CMDB: servidor y contenedores"
SRV=$(crear Computer "nutrianimales-srv01" '{"name":"nutrianimales-srv01","comment":"Servidor del stack NutriAnimales (Docker host)","serial":"NA-SRV01","entities_id":0}')
for c in nutrianimales_db nutrianimales_n8n nutrianimales_nginx nutrianimales_pgadmin nutrianimales_filebeat nutrianimales_glpi nutrianimales_glpi_db; do
  AP=$(crear Appliance "$c" "{\"name\":\"$c\",\"comment\":\"Contenedor Docker del stack\",\"entities_id\":0}")
  api GET "Appliance/$AP/Appliance_Item" | jq -e --argjson s "$SRV" 'type=="array" and any(.[]; .items_id==$s)' >/dev/null 2>&1 || \
    api POST "Appliance_Item" -d "{\"input\":{\"appliances_id\":$AP,\"itemtype\":\"Computer\",\"items_id\":$SRV}}" >/dev/null
done

echo "==> Regla de negocio: categoría -> SLA crítico"
RULE=$(api GET "RuleTicket?range=0-100" | jq -r '.[]|select(.name=="SLA crítico por categoría")|.id' | head -1)
if [ -z "$RULE" ]; then
  RULE=$(api POST RuleTicket -d '{"input":{"name":"SLA crítico por categoría","sub_type":"RuleTicket","match":"AND","is_active":1,"entities_id":0,"condition":3}}' | jq -r .id)
  api POST RuleCriteria -d "{\"input\":{\"rules_id\":$RULE,\"criteria\":\"itilcategories_id\",\"condition\":0,\"pattern\":\"$CAT\"}}" >/dev/null
  api POST RuleAction -d "{\"input\":{\"rules_id\":$RULE,\"action_type\":\"assign\",\"field\":\"slas_id_ttr\",\"value\":\"$SLA_C\"}}" >/dev/null
  echo "  + regla $RULE"
fi
if [ "${1:-}" = "--auditoria" ]; then
  echo "==> Auditoría interna: no conformidades y acciones correctivas"
  NCC=$(crear ITILCategory "Auditoría - No conformidad" '{"name":"Auditoría - No conformidad","is_incident":1,"is_request":1,"comment":"Hallazgos de la auditoría interna ISO/IEC 27001"}')
  nc() { # nombre contenido accion
    local id; id=$(crear Ticket "$1" "$(jq -n --arg n "$1" --arg c "$2" --argjson k "$NCC" '{name:$n,content:$c,type:2,urgency:3,impact:3,priority:3,itilcategories_id:$k,entities_id:0}')")
    if ! api GET "Ticket/$id/TicketTask" | jq -e 'type=="array" and length>0' >/dev/null 2>&1; then
      api POST TicketTask -d "$(jq -n --arg c "$3" --argjson i "$id" '{input:{tickets_id:$i,content:$c,state:1,actiontime:0}}')" >/dev/null
      echo "    acción correctiva registrada en #$id" >&2
    fi
  }
  nc "NC-01 Incidente automático sin solicitante ni técnico asignado (A.5.26)" \
     "Hallazgo: el incidente #1 creado por N8N quedó sin técnico asignado ni solicitante; no hay responsable de la respuesta, lo que debilita la trazabilidad exigida por A.5.26." \
     "Acción correctiva: ajustar el flujo G1 para asignar el grupo/técnico de TI y el solicitante al crear el incidente; verificar en la siguiente simulación."
  nc "NC-02 Alerta C3 inexacta por desfase de zona horaria (A.8.9 / A.5.26)" \
     "Hallazgo: durante la prueba de C3 la primera alerta informó 363 min abiertos cuando el incidente tenía 3 min, por interpretar la fecha de GLPI como UTC en lugar de America/Costa_Rica." \
     "Acción correctiva: calcular la antigüedad con luxon y zona America/Costa_Rica (aplicado en G1); añadir una prueba de C3 con umbral reducido antes de cada entrega."
fi
echo "OK  SLM=$SLM SLA_C=$SLA_C CAT=$CAT SRV=$SRV"
