#!/usr/bin/env bash
# Bouw de Ball v2 firmware lokaal en zet hem via wifi (OTA) op de Ball.
#
# Gebruik:  ./flash.sh <ip-of-hostname> [--clean] [--logs]
#   bv.     ./flash.sh 192.168.1.42
#           ./flash.sh 192.168.1.42 --clean   # afbeeldingen opnieuw downloaden
#
# Eenmalig nodig: "devices/Spotpear Balls/secrets.yaml" met
#   wifi_ssid: "..."
#   wifi_password: "..."
# (staat in .gitignore, wordt nooit gecommit)
#
# De apparaatnaam komt uit de config (name: esphome-web-0bac48).
# Overschrijven kan met DEVICE_NAME=... ./flash.sh <ip>

set -euo pipefail
cd "$(dirname "$0")"

NAME_ARGS=()
[[ -n "${DEVICE_NAME:-}" ]] && NAME_ARGS=(-s name "$DEVICE_NAME")
CONFIG="devices/Spotpear Balls/Ball_v2.yaml"
ESPHOME=".venv/bin/esphome"

if [[ $# -lt 1 ]]; then
  sed -n '2,13p' "$0"; exit 1
fi
DEVICE="$1"; shift
CLEAN=0; LOGS=0
for arg in "$@"; do
  case "$arg" in
    --clean) CLEAN=1 ;;
    --logs) LOGS=1 ;;
    *) echo "Onbekende optie: $arg"; exit 1 ;;
  esac
done

[[ -x "$ESPHOME" ]] || { python3 -m venv .venv && .venv/bin/pip install -q esphome; }
[[ -f "devices/Spotpear Balls/secrets.yaml" ]] || { echo "Maak eerst 'devices/Spotpear Balls/secrets.yaml' aan (zie bovenaan dit script)."; exit 1; }

if [[ $CLEAN -eq 1 ]]; then
  "$ESPHOME" "${NAME_ARGS[@]}" clean "$CONFIG"
  rm -rf "devices/Spotpear Balls/.esphome/external_files"
fi

EXTRA=(--no-logs)
[[ $LOGS -eq 1 ]] && EXTRA=()
"$ESPHOME" "${NAME_ARGS[@]}" run "$CONFIG" --device "$DEVICE" "${EXTRA[@]}"
