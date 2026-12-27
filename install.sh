#!/usr/bin/env bash
# Install the UART patch into the existing RaceHubOS 1.37.0 checkout.
# Run as the normal RaceHubOS user, with the server stopped.
set -euo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO="${1:-$HOME/RaceHubOS}"
PATCH="$HERE/racehubos-uart.patch"

if [[ "${EUID}" == 0 ]]; then
  echo "Bitte als normaler Benutzer (ohne sudo) ausführen." >&2
  exit 1
fi
cd -- "$REPO"
for dep in node npm git; do
  command -v "$dep" >/dev/null || { echo "Fehlendes Programm: $dep" >&2; exit 1; }
done
node -e 'const p=require("./package.json"); if(p.name!=="racehubos" || p.version!=="1.37.0") {console.error("Dieser Patch ist nur für RaceHubOS 1.37.0.");process.exit(1)} const [maj,min]=process.versions.node.split(".").map(Number); if(maj<22 || (maj===22 && min<13)) {console.error("Node.js >=22.13 erforderlich.");process.exit(1)}'
if ! git apply --check "$PATCH"; then
  echo "Die Quelldateien passen nicht zum Patch oder er ist schon installiert. Es wurden keine Dateien geändert." >&2
  exit 1
fi

BACKUP="$(mktemp -d "$PWD/.racehubos-uart-backup.XXXXXX")"
mkdir -p "$BACKUP/packages/backend"
cp -p package.json package-lock.json "$BACKUP/"
cp -p packages/backend/package.json "$BACKUP/packages/backend/"
echo "Sicherung der npm-Dateien: $BACKUP"

echo "Installiere SerialPort 13.0.0 ..."
npm install -w @racehubos/backend --save-exact serialport@13.0.0 --no-audit --no-fund
node --input-type=module -e 'import { SerialPort } from "serialport"; console.log("SerialPort verfügbar, USB-Geräte:", (await SerialPort.list()).map(p=>p.path).join(", ") || "(keine)");'

git apply --check "$PATCH"
git apply "$PATCH"
node --check packages/backend/src/services/serial.js
node --check packages/backend/src/services/controlUnit.js
node --check packages/backend/src/routes/bluetooth.js

echo
echo "UART-Patch installiert."
echo "RaceHubOS starten: cd \"$PWD\" && npm start"
echo "Im Browser: Einstellungen > Geräte > Suchen > Control Unit (USB – /dev/ttyUSB0)"
echo "Beim ersten Verbinden muss die eingeschaltete CU eine gültige Firmware-Antwort liefern."
echo "Die Oberfläche muss nicht neu gebaut werden."
echo "Weitere Hinweise: $HERE/README-DE.md"
