#!/usr/bin/env bash
# Corte de corriente vía Tasmota. Uso: ./tasmota-power.sh off
set -euo pipefail
PLUG="${PLUG_HOST:?define PLUG_HOST}"
case "${1:-}" in
  on)  curl -fsS "http://$PLUG/cm?cmnd=Power%20On"  >/dev/null ;;
  off) curl -fsS "http://$PLUG/cm?cmnd=Power%20Off" >/dev/null ;;
  *)   echo "uso: $0 on|off" >&2; exit 2 ;;
esac
echo "enchufe: ${1}"
