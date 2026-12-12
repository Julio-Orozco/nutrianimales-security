#!/usr/bin/env bash
# Genera el ZIP de entrega del Proyecto II con la estructura que pide el profesor.
set -euo pipefail
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
D="$T/proyecto2-nutrianimales"; mkdir -p "$D/script" "$D/docs"
cp .env.example README.md "$D/"
cp compose.yaml "$D/docker-compose.yml"   # nombre que pide el profesor
cp n8n/workflows/G1.json "$D/n8n_workflow.json"
cp scripts/hash_sshd.sh "$D/script/"
cp docs/0[1-5]_*.docx docs/0[1-5]_*.xlsx docs/06_informe_proyecto2.docx "$D/docs/" 2>/dev/null || true
[ -d evidencias/p2 ] && cp -r evidencias/p2 "$D/evidencias"
OUT="$PWD/proyecto2-nutrianimales.zip"; rm -f "$OUT"
(cd "$T" && python3 -I -m zipfile -c "$OUT" proyecto2-nutrianimales)
echo "Generado $OUT"; python3 -I -m zipfile -l "$OUT" | awk "NR>1{print \$1}" | head -40
# Verifica que ningún secreto de .env quedó dentro del ZIP
for v in GLPI_APP_TOKEN GLPI_USER_TOKEN GLPI_ADMIN_PASSWORD TELEGRAM_BOT_TOKEN; do
  val=$(grep -E "^$v=" .env | cut -d= -f2-); [ -n "$val" ] || continue
  python3 -I - "$OUT" "$val" <<'PY' || { echo "ERROR: el ZIP contiene $v" >&2; exit 1; }
import sys, zipfile
z = zipfile.ZipFile(sys.argv[1]); v = sys.argv[2].encode()
sys.exit(1 if any(v in z.read(n) for n in z.namelist()) else 0)
PY
done
echo "Verificación de secretos: OK"
