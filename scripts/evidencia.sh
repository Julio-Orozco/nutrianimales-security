#!/usr/bin/env bash
# Ejecuta un comando y guarda comando + hora + salida en evidencias/p2/ (evidencia del Proyecto II).
# Uso: bash scripts/evidencia.sh <nombre> -- <comando...>
set -uo pipefail
cd "$(dirname "$0")/.."
nombre=$1; shift; [ "${1:-}" = "--" ] && shift
mkdir -p evidencias/p2
f="evidencias/p2/$(date +%Y%m%d-%H%M%S)-$nombre.txt"
{ echo "# Fecha: $(date -Is)"; echo "# Comando: $*"; echo; "$@" 2>&1; echo; echo "# Código de salida: $?"; } | tee "$f"
echo ">> guardado en $f"
