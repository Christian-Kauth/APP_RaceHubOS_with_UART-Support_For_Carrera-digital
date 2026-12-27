# 🏁 RaceHubOS Extended

**Open-source race management for Carrera Digital 132/124 — USB-UART & ESP32 Bluetooth LE.**

Ein inoffizieller Fork von [RaceHubOS](https://github.com/AnselmeSDR/RaceHubOS), basierend auf Version **1.37.0**. Die Erweiterung ermöglicht es, eine Carrera Control Unit (CU) über einen USB-TTL-Adapter oder eine selbst gebaute ESP32-Bluetooth-Bridge mit dem Rennmanagement unter Linux zu verbinden.

Die bestehende RaceHubOS-Oberfläche und Rennlogik bleiben erhalten. Ein offizieller Carrera AppConnect-Adapter ist für diese beiden DIY-Anbindungen nicht erforderlich.

> **Status:** USB-UART und die ESP32-BLE-Bridge V2 wurden mit Carrera Digital 132, Control Unit 30352 und Ubuntu 26.04 erfolgreich in der Praxis verbunden. Digital 124 wird vom Basisprojekt unterstützt, wurde mit unserem konkreten Hardwareaufbau aber noch nicht separat getestet.

## ✨ Funktionen

| Funktion | Beschreibung |
| --- | --- |
| Live-Rundenzeiten | Runden erfassen, Bestzeiten und Rennpositionen anzeigen |
| Rennmanagement | Freies Training, Qualifikation, Rennen und Meisterschaften |
| Fahrer, Fahrzeuge und Strecken | Verwaltung und Auswertung in der bestehenden RaceHubOS-Oberfläche |
| USB-UART | Direkte Verbindung zur PC-UNIT-Schnittstelle über einen passenden FTDI- bzw. USB-TTL-Adapter |
| ESP32-BLE | Kabellose Verbindung ohne offiziellen AppConnect-Adapter |
| Simulator | RaceHubOS ohne angeschlossene Rennbahn ausprobieren |

Die Rennfunktionen, Statistiken, Sprachansagen und das Webinterface stammen aus dem ursprünglichen RaceHubOS-Projekt. Die zusätzlichen Schnittstellen verwenden dessen bestehende Protokoll- und Zeitmessungslogik.

![RaceHubOS-Rennansicht aus dem Basisprojekt](docs/screenshots/race.png)

## 🛠️ Voraussetzungen

- Ubuntu/Linux; für die Erweiterung wurde Ubuntu 26.04 verwendet
- Node.js **22.13 oder neuer** (getestet mit Node.js 22.22.1)
- npm 10 oder neuer und Git
- Carrera Digital 132/124 mit kompatibler Control Unit und PC-UNIT-Anschluss
- Für USB: USB-TTL-Adapter mit passendem Signalpegel, z. B. FT232
- Für BLE: ESP32 DevKit V4 mit klassischem ESP32-WROOM-32, geeigneter Logikpegelwandler, Bluetooth-fähiger PC und VS Code mit PlatformIO

Die Installation kann auch ohne angeschlossene Bahn erfolgen. Dann steht der integrierte Simulator zur Verfügung.

## 🚀 Installation unter Ubuntu

### 1. Systemabhängigkeiten installieren

```bash
sudo apt update
sudo apt install git build-essential python3 bluez libbluetooth-dev libudev-dev libcap2-bin
```

Node.js und npm entsprechend der oben genannten Versionen installieren, falls noch nicht vorhanden. Versionsprüfung:

```bash
node --version
npm --version
```

### 2. RaceHubOS Extended installieren

Das **modifizierte Repository** klonen oder als ZIP herunterladen und entpacken. Ersetze in der folgenden Zeile `REPOSITORY_URL` durch die Git-Clone-URL dieses Forks (nicht die unveränderte Upstream-Version).

```bash
git clone REPOSITORY_URL RaceHubOS-Extended
cd RaceHubOS-Extended
npm install
npm run build
npm start
```

Der Startvorgang generiert den Prisma-Client und führt bei Bedarf die Datenbankmigration aus. RaceHubOS ist anschließend standardmäßig unter folgender Adresse erreichbar:

**http://localhost:3000**

Falls du bereits eine RaceHubOS-Installation besitzt, sichere zuvor deine Datenbank und Konfiguration. Die Standard-SQLite-Datenbank befindet sich unter `packages/backend/prisma/dev.db`; bei einer individuell konfigurierten `DATABASE_URL` kann der Pfad abweichen. Stoppe den laufenden Server vor einer Sicherung oder einem Umbau. Der separate UART-Patch ist für die ursprüngliche Version 1.37.0 vorgesehen; in einem bereits gepatchten Fork muss er nicht nochmals angewendet werden.

> Bei einem Fork Updates bewusst durchführen: Ein Update auf eine unveränderte Upstream-Version kann die eigenen Änderungen überschreiben.

## 🔌 Variante A: USB-UART

### Verkabelung

| Carrera Control Unit | USB-TTL-Adapter |
| --- | --- |
| TX (Ausgang) | RX |
| RX (Eingang) | TX |
| GND | GND |

- UART: **19200 Baud, 8N1**, keine Hardware-Flusssteuerung.
- TX und RX werden gekreuzt. Nur die verifizierten Signal- und Masseanschlüsse der PC-UNIT-Buchse verwenden.
- Ein TTL-UART-Adapter ist erforderlich, kein RS-232-Adapter. Signalpegel vor dem Anschluss prüfen.
- Keine Versorgungsspannung der CU zum USB-Adapter oder zu einem UART-Pin führen.

### Serielle Zugriffsrechte

```bash
ls -l /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
sudo usermod -aG dialout "$USER"
```

Nach einer Änderung der Gruppenzugehörigkeit ab- und wieder anmelden. RaceHubOS als normaler Benutzer starten. Serielle Monitore und andere Programme, die den CU-Port geöffnet haben, schließen.

### Verbinden

1. Die CU einschalten und den USB-TTL-Adapter anschließen.
2. RaceHubOS im Browser öffnen.
3. Unter **Einstellungen → Control Unit** nach Geräten suchen.
4. **Control Unit (USB – /dev/ttyUSB0)** oder den tatsächlich verwendeten Port auswählen.
5. Verbinden. Der Treiber prüft zunächst, ob eine gültige CU-Firmwareantwort vorliegt.

Bei der Gerätesuche werden USB-Seriell-Ports aufgelistet, aber nicht mit CU-Befehlen angesprochen. Nicht jeder angezeigte USB-Seriell-Port ist eine Carrera-Bahn. Erst beim expliziten Verbindungsversuch findet die Firmwareprüfung statt. Wenn sich die Portnummer nach dem Abziehen ändert, erneut suchen.

## 📡 Variante B: ESP32 Bluetooth LE

Der ESP32 emuliert die für RaceHubOS relevante BLE-Schnittstelle eines AppConnect-Adapters und leitet die Befehle an die Carrera-CU weiter. Die Funkverbindung verwendet Bluetooth Low Energy, kein WLAN.

```text
┌──────────────────────┐        Bluetooth LE        ┌─────────────────┐
│   RaceHubOS / Ubuntu │ ◄─────────────────────────► │ ESP32 DevKit V4 │
└──────────────────────┘                             └────────┬────────┘
                                                        GPIO25 / GPIO26
                                                              │ UART
                                                      ┌───────┴────────┐
                                                      │  Levelshifter  │
                                                      └───────┬────────┘
                                                              │ PC-UNIT
                                                      ┌───────┴────────┐
                                                      │ Carrera CU     │
                                                      └────────────────┘
```

### Hardware

| Carrera CU | Levelshifter | ESP32 DevKit V4 |
| --- | --- | --- |
| TX | HV1 ↔ LV1 | **GPIO25 (RX)** |
| RX | HV2 ↔ LV2 | **GPIO26 (TX)** |
| GND | GND | GND |

Der Pegelwandler benötigt passende Referenzspannungen auf HV und LV. Bei einem verifizierten 5-V-UART-Anschluss: geregelte 5 V an HV und 3,3 V an LV; alle Masseanschlüsse verbinden. Der ESP32 wird beim Test separat über USB versorgt.

> [!WARNING]
> ESP32-GPIOs sind nicht für 5 V ausgelegt. Die PC-UNIT-Buchse kann auch eine deutlich höhere Versorgungsspannung führen. Diese darf niemals als UART-Signal oder direkt zur ESP32-/Pegelwandler-Versorgung verwendet werden. Die Tabelle zeigt bewusst Signalbezeichnungen statt einer ungeprüften mechanischen Stecker-Pinbelegung. Vor dem Verdrahten die Geräte ausschalten und Signalpegel sowie Anschlüsse verifizieren. Den bisherigen USB-UART-Adapter vollständig von der CU trennen.

### ESP32-Firmware aufspielen

Die Bridge V2 ist ein separates PlatformIO-Projekt (`Carrera-ESP32-BLE-Bridge-v2.zip`). Falls es noch nicht im Repository enthalten ist, wird es separat benötigt; es ist nicht Bestandteil des RaceHubOS-Backends.

1. Firmwareprojekt entpacken und in VS Code öffnen.
2. PlatformIO IDE installieren bzw. öffnen.
3. ESP32 über USB anschließen, Projekt **Build** und **Upload** ausführen.
4. Serial Monitor mit **115200 Baud** öffnen und die CU einschalten.
5. ESP32 per EN-Taste neu starten.

Alternativ im Terminal des Firmwareprojekts:

```bash
pio run
pio run -t upload
pio device monitor -b 115200
```

Die Firmware verwendet `esp32dev`, Arduino und die PlatformIO-Plattform `espressif32@6.10.0`.

Beispiel für einen erfolgreichen Start (Firmwareversion der CU kann abweichen):

```text
=== Carrera ESP32 BLE-UART bridge v2 ===
[UART] 19200 baud, 8N1, RX GPIO25, TX GPIO26
[CU] Firmware: 8339 (UART OK)
[BLE] Advertising payload confirmed (GAP status=0)
[BLE] Scan response confirmed (GAP status=0)
[BLE] Advertising START confirmed (GAP status=0)
[BLE] Advertising CONFIRMED: Control_Unit | MAC XX:XX:XX:XX:XX:XX
```

Im Serial Monitor fragt `v` bei getrennter BLE-Verbindung die CU-Version erneut ab. Mit `a` lassen sich die letzten BLE-Statuscodes prüfen. Eine erfolgreiche GAP-Bestätigung bedeutet, dass der Controller die Advertising-Operation angenommen hat; die Sichtbarkeit lässt sich per BLE-Scan überprüfen.

### Linux-Bluetooth-Berechtigungen (wichtig!)

RaceHubOS verwendet `@abandonware/noble`. Ein funktionierendes `bluetoothctl` bedeutet nicht automatisch, dass Noble den Adapter verwenden darf.

```bash
bluetoothctl show
rfkill list bluetooth
getcap "$(readlink -f "$(command -v node)")"
```

Falls das RaceHubOS-Log `adapter state unauthorized` meldet und `getcap` keine vorhandenen Berechtigungen anzeigt, kann die von Noble dokumentierte Linux-Capability gesetzt werden:

```bash
sudo setcap cap_net_raw+eip "$(readlink -f "$(command -v node)")"
getcap "$(readlink -f "$(command -v node)")"
```

Erwartete Ausgabe: der installierte Node-Pfad gefolgt von `cap_net_raw=eip`. Bei anderen bereits gesetzten Capabilities diese nicht blind überschreiben.

> **Sicherheit:** Diese Capability gilt für alle Programme, die diese Node-Binärdatei nutzen, und erlaubt auch Raw-Sockets außerhalb von Bluetooth. Nur auf einem vertrauenswürdigen System mit vertrauenswürdigem Code setzen; RaceHubOS nicht als Root starten. Wer die zusätzliche Capability nicht mehr benötigt und zuvor keine anderen Capabilities gesetzt hatte, kann sie mit `sudo setcap -r "$(readlink -f "$(command -v node)")"` wieder entfernen. Nach einem Node.js-Update kann die Berechtigung erneut nötig sein.

RaceHubOS stoppen und anschließend, im RaceHubOS-Projektordner, neu starten:

```bash
NOBLE_HCI_DEVICE_ID=0 NOBLE_REPORT_ALL_HCI_EVENTS=1 npm start
```

`0` bezeichnet den ersten HCI-Adapter (`hci0`); bei mehreren Adaptern entsprechend anpassen. `NOBLE_REPORT_ALL_HCI_EVENTS=1` kann helfen, wenn Noble einzelne Advertising-Pakete nicht übergibt.

### Drahtlos verbinden

- Eine ggf. aktive CU-USB-Verbindung trennen.
- CU und ESP32 einschalten und die UART-Firmwareantwort prüfen.
- BLE-Suche zur Kontrolle: `bluetoothctl --timeout 15 scan le` oder eine BLE-Scanner-App wie nRF Connect.
- In RaceHubOS **Einstellungen → Control Unit → Suchen** wählen.
- Das BLE-Gerät `Control Unit` auswählen und verbinden. Der vom ESP32 gesendete lokale Name lautet `Control_Unit`.

Eine manuelle Bluetooth-Kopplung ist nicht erforderlich. Der ESP32 ist für einen BLE-Client gleichzeitig vorgesehen. Andere Clients vor der Verbindung schließen bzw. trennen. Die MAC-Adresse ist gerätespezifisch.

### Technische BLE-Daten

| Parameter | Wert |
| --- | --- |
| Gerätename | `Control_Unit` |
| GATT-Service | `39df7777-b1b4-b90b-57f1-7144ae4e4a6a` |
| Write | `39df8888-b1b4-b90b-57f1-7144ae4e4a6a` |
| Notify | `39df9999-b1b4-b90b-57f1-7144ae4e4a6a` |
| UART zur CU | 19200 Baud, 8N1 |
| ESP32 UART-Pins | RX GPIO25, TX GPIO26 |

## 🏎️ Erste Runden fahren

1. Eine Strecke, Fahrzeuge und Fahrer in RaceHubOS anlegen.
2. Die Fahrzeug-/Reglerzuordnung korrekt konfigurieren.
3. Unter **Freies Fahren** ein freies Training starten.
4. Die Control Unit ggf. über **CU fortsetzen** oder die physische START-Taste freigeben, sofern kein Hindernis auf der Strecke besteht.
5. Die Start-/Ziellinie passieren; die erste Durchfahrt dient als Zeitreferenz, danach erscheinen die Rundenzeiten.

Für die ersten Steuerungstests Gasregler loslassen und auf eine freie Strecke achten. Die BLE-Bridge sendet keine selbstständigen Fahrbefehle und löst bei einem Verbindungsverlust keinen automatischen Fahrzeugstopp aus. Bei Bedarf die CU unmittelbar physisch bedienen.

## 🐛 Fehlersuche

| Problem | Lösung |
| --- | --- |
| `adapter state unauthorized` | Noble-Berechtigung (`cap_net_raw`) prüfen; RaceHubOS normal neu starten |
| ESP32 am Handy sichtbar, aber nicht in RaceHubOS | Noble-Rechte, HCI-Adapter, laufende Scans und exakten BLE-Namen prüfen |
| `No valid firmware reply; RX bytes: 0` | RX/TX, gemeinsame Masse, Pegelwandler, CU-Stromversorgung und GPIO25/26 kontrollieren |
| `<break>` im seriellen Monitor | Signalpegel, Masse, Pinbelegung und UART-Einstellungen prüfen |
| `ENOENT ... /dev/ttyUSB0` | USB-Port existiert nicht mehr; erneut nach Geräten suchen, alten Eintrag vergessen |
| USB `Permission denied` | Benutzer in `dialout` aufnehmen und neu anmelden |
| Port lässt sich nicht öffnen | Serial Monitor oder andere Anwendung beenden, die den Port belegt |
| `EADDRINUSE ... :3000` | Ein Server läuft bereits auf Port 3000; vorhandenen Prozess nutzen oder geordnet beenden |
| BLE verbunden, CU antwortet nicht | Mit getrennter BLE-Verbindung im ESP-Monitor `v` senden und UART prüfen |

Hilfreiche Diagnosebefehle:

```bash
bluetoothctl list
bluetoothctl show
bluetoothctl --timeout 15 scan le
ls -l /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
ss -ltnp 'sport = :3000'
```

### Optional: per API verbinden

Wenn der ESP32 bereits sichtbar ist, kann der Verbindungsversuch auch direkt mit seiner BLE-MAC-Adresse (in Kleinbuchstaben) angestoßen werden. Ersetze `xx:xx:xx:xx:xx:xx` durch die Adresse deines Geräts:

```bash
curl -X POST http://localhost:3000/api/bluetooth/connect \
  -H 'Content-Type: application/json' \
  -d '{"address":"xx:xx:xx:xx:xx:xx"}'
```

Die API verwendet weiterhin Noble und umgeht deshalb nicht dessen Zugriffsberechtigungen.

## 🧑‍💻 Technische Basis und Entwicklung

- **Frontend:** React, Vite, Tailwind CSS, Socket.IO
- **Backend:** Node.js, Express, Socket.IO, Prisma, SQLite
- **USB-Transport:** SerialPort 13, Linux-Geräte `/dev/ttyUSB*` und `/dev/ttyACM*`
- **BLE-Transport:** Noble / Bluetooth Low Energy
- **ESP32-Firmware:** Arduino-C++, PlatformIO, UART2, BLE GATT

```text
packages/backend/src/services/serial.js       # Neuer USB-UART-Transport
packages/backend/src/services/controlUnit.js  # Anbindung der Transportwege
packages/backend/src/routes/bluetooth.js     # Geräte-Suche und Verbindung
packages/backend/src/services/ble.js         # Bestehender BLE-Transport
packages/frontend/                          # RaceHubOS-Oberfläche
```

Entwicklungsmodus: `npm run dev`. Die Tests für den Backend-Transport und die betroffenen Routen können gezielt aus dem Projektordner ausgeführt werden:

```bash
npm run test -w @racehubos/backend -- serial.test.js ble.test.js controlUnit.test.js bluetoothRoutes.test.js configRoutes.test.js syncService.test.js
```

**Bisherige Verifikation:** 105 gezielte Backend-Tests des USB-Patches bestanden; zusätzlich erfolgreicher SerialPort-Test mit einer virtuellen seriellen Schnittstelle. Beim gesamten Backend-Testlauf waren 900 von 910 Tests erfolgreich; die zehn fehlschlagenden Add-on-Loader-Tests traten auch im unveränderten Quellarchiv auf. Die ESP32-Firmware V2 wurde erfolgreich kompiliert und ihr UART-Protokolltest bestand. Beide Verbindungswege wurden anschließend mit echter Carrera-Hardware genutzt. Die Testzahlen beschreiben den Entwicklungsstand der Erweiterung, keine dauerhaft garantierte CI-Abdeckung.

## 🔭 Ideen für weitere Erweiterungen

- [ ] 3D-gedrucktes ESP32-Gehäuse
- [ ] Integrierte, geeignete Spannungsversorgung mit Schutzbeschaltung
- [ ] Status-LED für CU-UART und BLE-Verbindung
- [ ] Dokumentation weiterer Hardwarevarianten und Tests mit Digital 124
- [ ] Optionale externe Rundenzeit- und Zuschauerdisplays

Diese Ideen sind noch nicht Bestandteil der aktuellen Erweiterung. Beiträge, Hardwaretests und Rückmeldungen sind willkommen.

## 📄 Lizenz und Danksagung

RaceHubOS steht unter der **GNU Affero General Public License, Version 3 oder später** (AGPL-3.0-or-later). Die RaceHubOS-Änderungen werden unter derselben Lizenz bereitgestellt. Siehe [LICENSE](LICENSE) und [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Die Original-Lizenzdateien, Quellcode-Hinweise und Credits sollten beim Veröffentlichen des Forks erhalten bleiben.

Ein großes Dankeschön an die Entwickler des ursprünglichen RaceHubOS-Projekts **Anselme Schneider** und **Romain Danna**, sowie an die Slotcar-Community und deren Protokoll-Dokumentation.

### Referenzen

- [RaceHubOS – Originalprojekt](https://github.com/AnselmeSDR/RaceHubOS)
- [RaceHubOS – offizielle Projektwebsite](https://anselmesdr.github.io/RaceHubOS/)
- [carreralib – Thomas Kemmer](https://github.com/tkem/carreralib)
- [OpenLap – Thomas Kemmer](https://github.com/tkem/openlap)
- [slotbaer.de – Stephan Hess](http://www.slotbaer.de/)
- [PC-UNIT-Schnittstelle – Redlich Electronics](https://www.redlichelectronics.de/pc-unit.html)
- [Noble – Linux-BLE-Berechtigungen](https://github.com/abandonware/noble)

RaceHubOS Extended ist ein inoffizielles Community-Projekt und steht nicht in Verbindung mit Carrera. Die Markennamen dienen ausschließlich der Beschreibung der Kompatibilität. Die Hardware-Erweiterung wird auf eigene Verantwortung verwendet. Die BLE-Bridge bietet in dieser Version keine individuelle Authentifizierung: nur im vertrauenswürdigen Umfeld betreiben und bei Nichtgebrauch ausschalten. RaceHubOS lokal bzw. in einem geschützten Netz betreiben, nicht ungeschützt im Internet verfügbar machen.

**Viel Spaß beim Rennen! 🏁**
