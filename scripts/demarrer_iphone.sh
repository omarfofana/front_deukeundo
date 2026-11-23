#!/bin/zsh
# Démarre le simulateur iPhone 15 et l'affiche dans DeviceHub.
#
# Avec Xcode 27, l'app « Simulator » n'existe plus : elle est remplacée par
# DeviceHub (/Applications/Xcode.app/Contents/Applications/DeviceHub.app).
# `open -a Simulator` échoue donc, il faut ouvrir DeviceHub.
#
# Usage :
#   ./scripts/demarrer_iphone.sh            démarre l'iPhone et ouvre DeviceHub
#   ./scripts/demarrer_iphone.sh --run      idem, puis lance l'app (flutter run)

set -e

APPAREIL="iPhone 15"

etat=$(xcrun simctl list devices | grep -m1 "    $APPAREIL (" || true)
if [[ -z "$etat" ]]; then
  echo "Aucun simulateur nommé « $APPAREIL ». Liste disponible :"
  xcrun simctl list devices available
  exit 1
fi

if [[ "$etat" != *"(Booted)"* ]]; then
  echo "Démarrage de $APPAREIL…"
  xcrun simctl boot "$APPAREIL"
  # Attend que l'iPhone ait fini de démarrer.
  xcrun simctl bootstatus "$APPAREIL" > /dev/null
fi
echo "$APPAREIL est démarré."

open -a DeviceHub

if [[ "$1" == "--run" ]]; then
  cd "$(dirname "$0")/.."
  flutter run -d "$APPAREIL"
fi
