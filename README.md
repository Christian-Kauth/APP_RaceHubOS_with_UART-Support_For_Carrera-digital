# 🏁 RaceHubOS Extended – Carrera Digital DIY-Rennzentrale

**USB-UART- und ESP32-BLE-Anbindung für RaceHubOS 1.37.0 – mit Raspberry Pi 4, TV-Kiosk und mobiler Rennsteuerung.**

Ein inoffizielles Community-Projekt zur Erweiterung von [RaceHubOS](https://github.com/AnselmeSDR/RaceHubOS) für Carrera Digital 132/124. Ziel ist eine eigenständige, kostengünstige Rennzentrale, die Rundenzeiten, Platzierungen, Training, Qualifikation und Rennen auf einem Fernseher darstellt und sich im lokalen Netzwerk über Smartphone, Tablet oder PC bedienen lässt.

Die Carrera Control Unit kann entweder direkt über einen USB-TTL-Adapter oder drahtlos über eine selbst entwickelte ESP32-Bluetooth-Low-Energy-Bridge angebunden werden. Ein offizieller Carrera AppConnect-Adapter ist dafür nicht erforderlich.

> [!IMPORTANT]
> Dieses Repository **ist ein Erweiterungs- und Patch-Projekt**, keine vollständige RaceHubOS-Distribution. Es enthält den USB-UART-Patch, sein Installationsskript und ein Diagnoseprogramm. Die Anwendung selbst wird aus dem Originalprojekt installiert. Die ESP32-Firmware und die Gehäuse-CAD-Dateien gehören zum separaten Hardware-/Firmwareprojekt.

**Projektstand:** 28.12.2026 · RaceHubOS 1.37.0 · ESP32 BLE Bridge V3

## Inhaltsverzeichnis

- [Projektübersicht](#projektübersicht)
- [Komponenten und Voraussetzungen](#komponenten-und-voraussetzungen)
- [Installation von RaceHubOS](#installation-von-racehubos)
- [Variante A: USB-UART](#variante-a-usb-uart)
- [Variante B: ESP32 Bluetooth LE](#variante-b-esp32-bluetooth-le)
- [Bluetooth unter Linux einrichten](#bluetooth-unter-linux-einrichten)
- [RaceHubOS einrichten und Rennen fahren](#racehubos-einrichten-und-rennen-fahren)
- [Raspberry Pi als automatische Rennzentrale](#raspberry-pi-als-automatische-rennzentrale)
- [Rennsteuerung über Smartphone oder Tablet](#rennsteuerung-über-smartphone-oder-tablet)
- [Betrieb, Datensicherung und Updates](#betrieb-datensicherung-und-updates)
- [Fehlersuche](#fehlersuche)
- [Tests und bekannte Einschränkungen](#tests-und-bekannte-einschränkungen)
- [Lizenz und Danksagung](#lizenz-und-danksagung)

## Projektübersicht

```text
                              Lokales Netzwerk (WLAN / LAN)
                            ┌─────────────────────────────┐
                            │ Smartphone / Tablet / PC    │
                            │ Rennverwaltung im Browser   │
                            └──────────────┬──────────────┘
                                           │ HTTP / WebSocket
                                           ▼
┌─────────────────────┐    HDMI     ┌────────────────────────┐
│ Fernseher, 42 Zoll  │◄─────────────│ Raspberry Pi 4 (4 GB)  │
│ 1280 × 720, Kiosk   │             │ RaceHubOS + Chromium   │
└─────────────────────┘             └───────┬──────────┬─────┘
                                            │          │
                              Variante A    │          │ Variante B
                                  USB-UART  │          │ Bluetooth LE
                                            │          ▼
                                            │   ┌───────────────┐
                                            │   │ ESP32 DevKit  │
                                            │   │ RGBW-Status-LED│
                                            │   └──────┬────────┘
                                            │          │ UART2
                                            │   ┌──────┴────────┐
                                            │   │ Levelshifter  │
                                            │   └──────┬────────┘
                                            ▼          ▼
                                       ┌─────────────────┐
                                       │ Carrera CU 30352│
                                       │ PC-UNIT-Port    │
                                       └─────────────────┘
```

Die beiden Verbindungswege sind **Alternativen**, nicht zwei gleichzeitig anzuschließende UART-Master. Für den drahtlosen Betrieb kommuniziert der ESP32 per BLE mit dem Raspberry Pi; die Verbindung vom Smartphone zur RaceHubOS-Anwendung erfolgt dagegen per WLAN/LAN.

### Funktionen und Projektstatus

| Funktion | Status |
| --- | --- |
| Rundenzeiten, Bestzeiten und Rennpositionen | ✅ Vorhandene RaceHubOS-Funktionen |
| Freies Training, Qualifikation, Rennen, Fahrer-/Fahrzeugverwaltung | ✅ Vorhandene RaceHubOS-Funktionen |
| USB-UART mit FTDI FT232 unter Ubuntu | ✅ Mit realer Carrera Digital 132 verwendet |
| ESP32-BLE-Bridge, UART2 und Firmwareprüfung | ✅ Mit realer Carrera Digital 132 verwendet |
| RGBW-NeoPixel-Statusanzeige an GPIO18 (V3) | ✅ Implementiert, kompiliert und am Aufbau verwendet |
| 3D-gedrucktes ESP32-Gehäuse | ✅ Realisiert; CAD-Dateien im separaten Hardwareprojekt |
| RaceHubOS auf Raspberry Pi 4, 64 Bit | ✅ Installiert und in Betrieb |
| Automatischer Serverstart per systemd | ✅ Eingerichtet und getestet |
| Chromium-Vollbild, Autologin, 720p, Bildschirm dauerhaft aktiv | ✅ Kiosk-Aufbau eingerichtet und in Betrieb |
| Bedienung per Browser aus dem lokalen Netzwerk | ✅ Getestet |
| Regulärer Software-Neustart des konkreten Raspberry Pi | ⚠️ Schlägt im beschriebenen Aufbau fehl; Kaltstart funktioniert |

Die Rennlogik, Benutzeroberfläche, Statistiken und Speicherung stammen aus dem ursprünglichen RaceHubOS-Projekt. Die UART-Erweiterung fügt einen zusätzlichen Transport hinzu; die ESP32-Bridge nutzt die bereits vorhandene BLE-Unterstützung. Die Firmware der Carrera Control Unit wird dabei weder ersetzt noch aktualisiert.

### Inhalt dieses Repositories

```text
APP_RaceHubOS_with_UART-Support_For_Carrera-digital/
├── README.md                      # Diese vollständige Projektdokumentation
├── LICENSE                        # AGPL-3.0-Lizenz
├── install.sh                     # Installiert den USB-UART-Patch
├── check-cu.mjs                   # Separater UART-Firmware-Verbindungstest
├── racehubos-uart.patch            # Änderungen für RaceHubOS 1.37.0
└── RaceHubOS-UART-1.37.0.zip       # Separates Patch-Paket zum Entpacken
```

Ältere Stände enthalten außerdem `README-DE.md` und `Installationsanleitung.txt`. Diese beschreiben den ursprünglichen Patch und werden durch diese End-to-End-Anleitung inhaltlich abgelöst. Die ZIP-Datei ist nur eine alternative Paketform; bei Verwendung der direkt im Repository liegenden `install.sh` muss sie nicht nochmals entpackt werden.

**Separates Projekt:** `ESP32_BLE-Bridge_For_Carrera-digital` enthält die ESP32-Firmware (PlatformIO), Versionshistorie, Hardwarefotos und CAD-Dateien. Es wird zusätzlich benötigt, wenn die drahtlose Variante nachgebaut werden soll. Die Firmware ist nicht im UART-Patch enthalten.

## Komponenten und Voraussetzungen

### Getesteter Aufbau

| Komponente | Konfiguration |
| --- | --- |
| Rennbahn | Carrera Digital 132 |
| Control Unit | Carrera CU 30352, beobachtete Firmware `8339` |
| PC-System | Ubuntu 26.04, x86_64 |
| Rennzentrale | Raspberry Pi 4 Model B mit 4 GB RAM |
| Pi-System | Raspberry Pi OS mit Desktop, 64 Bit, Debian 13 (Trixie), `aarch64` |
| Speichermedium | MicroSD, nominal 16 GB im vorhandenen Aufbau; 32 GB oder mehr bieten mehr Reserve |
| Display | 42-Zoll-Fernseher, 1280 × 720 Pixel (HDMI) |
| Node.js | 22.x, mindestens 22.13.0; auf dem Pi getestet mit 22.24.0 |
| npm | Mindestens 10; auf dem Pi getestet mit 10.9.9 |
| RaceHubOS | 1.37.0, siehe festgelegten Upstream-Commit |
| Drahtlostechnik | Klassischer ESP32 DevKit V4, BLE, UART2 (GPIO25/26) |
| Statusanzeige | Ein RGBW-NeoPixel an GPIO18, Firmware V3 |

Beim Originalprojekt wird auch Carrera Digital 124 unterstützt. Die vollständige DIY-Hardwarekette wurde bisher mit Digital 132 geprüft; Digital 124 wurde nicht separat praktisch validiert.

### Hardwareliste für die BLE-Variante

- Carrera Digital Control Unit 30352 mit PC-UNIT-Anschluss
- ESP32 DevKit V4 mit BLE-fähigem klassischem ESP32 (im Aufbau ESP32-WROVER-E)
- Mindestens zweikanaliger, geeigneter Logikpegelwandler für RX/TX
- Geeigneter PC-UNIT-Stecker und verifizierte Signalverdrahtung
- Geeignete geregelte Stromversorgung des ESP32 und des Pegelwandlers; zum ersten Test separates USB-Netzteil
- Ein RGBW-NeoPixel, SK6812-kompatibles 800-kHz-Signal (V3, optional für reine Bridge-Funktion bei entsprechend angepasstem Build)
- 3D-gedrucktes Gehäuse; der Aufbau sieht Platz für ESP32, Pegelwandler, LED und Spannungsversorgung vor
- Raspberry Pi 4 mit passendem Netzteil, MicroSD, Micro-HDMI-Kabel sowie Netzwerkzugang

USB-UART-Alternative: FT232/geeigneter USB-TTL-Adapter statt ESP32, mit zum gemessenen CU-Signalpegel passendem UART-Pegel.

> [!WARNING]
> **Elektrische Sicherheit:** Die tatsächliche Pinbelegung und UART-Pegel des PC-UNIT-Anschlusses vor dem Anschluss verifizieren. TTL-UART ist nicht RS-232. ESP32-GPIOs sind nicht 5-V-tolerant. Die CU-Buchse kann eine höhere Versorgungsspannung führen; diese niemals direkt an ESP32, LED, UART oder Pegelwandler-Referenz anschließen. Für einen von der CU versorgten Aufbau ist eine separat ausgelegte, geregelte und geeignete Spannungsversorgung erforderlich. Nicht anhand von Kabelfarben oder Fotos auf die Pinbelegung schließen. Die folgenden Tabellen verwenden bewusst Signalnamen statt einer ungeprüften mechanischen Steckernummerierung. Vor dem Verdrahten Geräte ausschalten und den jeweils anderen UART-Adapter trennen.

## Installation von RaceHubOS

Die Installation ist für Ubuntu/Linux und Raspberry Pi OS 64 Bit beschrieben. Der USB-UART-Patch ist auf **RaceHubOS 1.37.0** und die Quelldateien des folgenden ursprünglichen Commits abgestimmt:

```text
3cda66b4728ecaf1cf8cb07b433e89e8d5f734e4
```

Eine bereits laufende Installation erst stoppen und Daten sichern. Nicht über eine existierende Installation klonen und keine ungeprüften Updates auf neue Upstream-Versionen durchführen.

### 1. Raspberry Pi OS vorbereiten (nur Raspberry Pi)

Im Raspberry Pi Imager auswählen:

- Gerät: **Raspberry Pi 4**
- Betriebssystem: **Raspberry Pi OS (64 Bit) mit Desktop**, Debian Trixie
- Kein Full-Image erforderlich; optional wäre Lite für einen reinen Server ohne Bildschirm geeignet, nicht für die hier gezeigte Desktop-Kiosk-Anleitung
- MicroSD als Ziel, Hostname z. B. `carrera-racehub`
- Eigenen Benutzer, sicheres Passwort, WLAN/LAN und SSH konfigurieren

Nach dem ersten Start kann der Pi vom Laptop aus per SSH eingerichtet werden. Passe Benutzername und Adresse an die eigene Installation an. Die Adresse kann im Router oder per `hostname -I` am Pi ermittelt werden:

```bash
ssh BENUTZER@carrera-racehub.local
```

Alle weiteren Installationsbefehle werden auf dem Zielsystem ausgeführt, nicht auf dem Laptop. `uname -m`, `free -h` und `cat /etc/os-release` helfen bei der Kontrolle. Erwartete Architektur des Pi-Images: `aarch64`.

### 2. Systempakete installieren

```bash
sudo apt update
sudo apt install -y git curl ca-certificates xz-utils unzip \
  build-essential python3 pkg-config bluez libbluetooth-dev \
  libudev-dev libcap2-bin
```

Für die Darstellung direkt am Raspberry Pi zusätzlich Chromium installieren (falls noch nicht vorhanden):

```bash
sudo apt install -y chromium
```

Auf Raspberry Pi OS kann je nach Paketstand auch ein ausführbares `chromium-browser` vorhanden sein. Prüfen:

```bash
command -v chromium || command -v chromium-browser
```

Chromium wird auf einem reinen RaceHubOS-Server nicht benötigt, wenn ausschließlich andere Geräte über den Browser zugreifen.

### 3. Node.js und npm bereitstellen

```bash
node --version
npm --version
```

Erforderlich sind Node.js **22.13.0 oder neuer** sowie npm **10 oder neuer** laut `package.json` des Basisprojekts. Empfohlen wird für diese festgelegte Version eine kompatible Node-22-LTS-Version. Für die spätere systemd-Konfiguration sollte Node systemweit über einen festen Pfad erreichbar sein.

Beispiel für einen frisch installierten Raspberry Pi 4 mit `aarch64`: die im Aufbau getestete Node-Version 22.24.0 aus dem [offiziellen Node.js-Archiv](https://nodejs.org/dist/) installieren. Bei einem bereits passend installierten Node diesen Schritt überspringen. Auf x86_64 ist das ARM64-Archiv nicht geeignet.

```bash
NODE_VERSION=v22.24.0
NODE_ARCH=linux-arm64
NODE_ARCHIVE="node-${NODE_VERSION}-${NODE_ARCH}.tar.xz"
NODE_BASE="https://nodejs.org/dist/${NODE_VERSION}"

cd "$HOME"
curl -fLO "$NODE_BASE/$NODE_ARCHIVE"
curl -fLO "$NODE_BASE/SHASUMS256.txt"
grep "  ${NODE_ARCHIVE}$" SHASUMS256.txt | sha256sum --check -
```

Nur wenn der Download vorhanden und die Prüfsumme korrekt ist (`OK`), fortfahren:

```bash
sudo tar -xJf "$NODE_ARCHIVE" -C /opt
sudo ln -sfn "/opt/node-${NODE_VERSION}-${NODE_ARCH}/bin/node" /usr/local/bin/node
sudo ln -sfn "/opt/node-${NODE_VERSION}-${NODE_ARCH}/bin/npm" /usr/local/bin/npm
sudo ln -sfn "/opt/node-${NODE_VERSION}-${NODE_ARCH}/bin/npx" /usr/local/bin/npx

node --version
npm --version
command -v node
command -v npm
```

Diese Symlinks sind für eine neue Installation gedacht; vorhandene eigene `/usr/local/bin`-Installationen nicht ungeprüft überschreiben. Ist die Beispielversion nicht verfügbar, eine verfügbare kompatible offizielle 22.x-Version wählen und die Variablen entsprechend anpassen. Bei einem bereits installierten Node über einen Versionsmanager muss für systemd der tatsächliche ausführbare Pfad und dessen `PATH` konfiguriert werden.

### 4. Unveränderten RaceHubOS-Quellcode installieren

```bash
cd "$HOME"
git clone https://github.com/AnselmeSDR/RaceHubOS.git RaceHubOS
cd "$HOME/RaceHubOS"
git checkout --detach 3cda66b4728ecaf1cf8cb07b433e89e8d5f734e4
```

Der Checkout ist absichtlich an einen festen Commit gebunden, nicht an den jeweils aktuellen Upstream-Branch. Alternativ ist das ursprüngliche Quellarchiv **genau dieses Stands** verwendbar. Bei einem bestehenden Checkout prüfen, dass Version und Patch-Kontext passen; die Installation nicht doppelt patchen.

### 5. Dieses Patch-Repository bereitstellen

Auf GitHub **Code → Download ZIP** auswählen, entpacken und den entpackten Ordner auf das Zielsystem übertragen. Wenn die ZIP-Datei auf dem Laptop liegt, kann sie dort per `scp` übertragen werden (der tatsächliche Dateipfad muss existieren):

```bash
# Auf dem Laptop ausführen; Beispiel für einen Download im Benutzerordner
scp "$HOME/Downloads/APP_RaceHubOS_with_UART-Support_For_Carrera-digital-main.zip" \
    BENUTZER@carrera-racehub.local:~/
```

Danach auf dem Pi (oder auf Ubuntu im eigenen Download-Ordner):

```bash
cd "$HOME"
unzip APP_RaceHubOS_with_UART-Support_For_Carrera-digital-main.zip
cd APP_RaceHubOS_with_UART-Support_For_Carrera-digital-main
bash install.sh "$HOME/RaceHubOS"
```

Bei einem anderen Verzeichnisnamen entsprechend anpassen. Ist dieses Repository bereits lokal entpackt oder geklont, genügt der Aufruf `bash install.sh "$HOME/RaceHubOS"` aus dessen Wurzelverzeichnis.

Der Installer:

1. Prüft den Dateistand und RaceHubOS 1.37.0.
2. Sichert die npm-Konfigurationsdateien im RaceHubOS-Projekt (`.racehubos-uart-backup.*`).
3. Installiert `serialport@13.0.0` und überprüft die native Bibliothek.
4. Wendet den Quellcode-Patch an und prüft die Syntax der geänderten Dateien.

Er löscht keine Renndatenbank. **Nicht mit `sudo` ausführen.** Der Patch wird für USB-UART benötigt. Wer ausschließlich die BLE-Bridge einsetzen möchte, kann den Patch überspringen; BLE wird bereits vom Ausgangsprojekt unterstützt.

### 6. npm-Abhängigkeiten installieren und Frontend erstellen

```bash
cd "$HOME/RaceHubOS"
npm install --include=dev --no-audit --no-fund
npm run build
```

Die Entwicklungsabhängigkeiten werden benötigt, um Vite und das Frontend-Build bereitzustellen. Bei erstmaliger Installation sind npm-Warnungen zu älteren Paketen nicht automatisch ein Installationsfehler; ein tatsächlicher Fehler bzw. ein nicht erfolgreich beendeter Build muss dagegen behoben werden. Das Herunterladen und Kompilieren nativer Bibliotheken kann auf dem Pi einige Zeit dauern.

### 7. RaceHubOS manuell starten

Für einen ersten Test, noch ohne automatische Diensteinrichtung:

```bash
cd "$HOME/RaceHubOS"
npm start
```

Für BLE zunächst auch die [Bluetooth-Einrichtung](#bluetooth-unter-linux-einrichten) durchführen und den Startbefehl aus diesem Abschnitt verwenden. Beim Start werden der Prisma-Client generiert und bei einem Versionswechsel die Datenbankmigrationen geprüft. Ein bereits gebautes Frontend wird standardmäßig auf Port 3000 ausgeliefert.

Browser auf dem Zielsystem: <http://localhost:3000>

Vom Laptop aus: `http://carrera-racehub.local:3000` (oder die IP des Pi). Zum Beenden eines manuell gestarteten Servers `Strg+C` im zugehörigen Terminal verwenden. Später übernimmt systemd den Start.

## Variante A: USB-UART

### Verdrahtung und Parameter

| Carrera Control Unit (PC-UNIT) | USB-TTL-Adapter |
| --- | --- |
| TX (Ausgang) | RX |
| RX (Eingang) | TX |
| GND | GND |

**UART:** 19200 Baud, 8 Datenbits, keine Parität, 1 Stoppbit (8N1), keine Hardware-Flusssteuerung. Nur geeignete Signalpegel verwenden. Keine Versorgungspins zwischen CU und USB-Adapter verbinden; die CU-eigene Versorgung nicht an die USB-Schnittstelle führen.

### Linux-Zugriffsrechte

```bash
ls -l /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
sudo usermod -aG dialout "$USER"
```

Nach der Gruppenänderung vollständig ab- und wieder anmelden (auch SSH-Sitzungen neu aufbauen). Falls RaceHubOS bereits einen Systemdienst verwendet, diesen danach neu starten. Der USB-Port kann sich nach Entfernen und erneutem Einstecken ändern.

### Firmwareantwort separat prüfen

RaceHubOS und alle seriellen Monitore zuvor beenden, damit der Port frei ist. Die CU einschalten. Aus dem entpackten Patch-Projekt:

```bash
node check-cu.mjs "$HOME/RaceHubOS" /dev/ttyUSB0
```

Passe den Port an dein Gerät an. Das Diagnoseprogramm sendet ausschließlich die Versionsabfrage und schließt anschließend den Port. Eine gültige Antwort, etwa Firmware `8339`, bestätigt die UART-Kommunikation; die konkrete Firmwareversion ist geräteabhängig.

### Im Webinterface verbinden

1. CU einschalten und USB-TTL-Adapter anschließen.
2. RaceHubOS starten und im Browser öffnen.
3. **Einstellungen → Control Unit → Nach einer Control Unit suchen**.
4. **Control Unit (USB – /dev/ttyUSB0)** bzw. den richtigen Port auswählen und verbinden.

Bei der Suche werden `/dev/ttyUSB*` und `/dev/ttyACM*` nur aufgelistet; nicht jedes USB-Seriell-Gerät ist eine CU. Erst bei Auswahl sendet der Treiber die Firmwareabfrage. Bluetooth und Simulator bleiben verfügbar. Nach Abziehen des USB-Kabels ist derzeit eine manuelle Wiederverbindung erforderlich. Stabile Gerätelinks werden in diesem Patch nicht direkt als CU-Pfade unterstützt; bei geänderter Portnummer erneut suchen.

## Variante B: ESP32 Bluetooth LE

### Funktionsprinzip

Die ESP32-Firmware emuliert die für RaceHubOS relevante BLE-GATT-Schnittstelle und übersetzt Daten bidirektional in das Carrera-UART-Protokoll. Die Bridge verwendet **Bluetooth Low Energy**, kein WLAN. Das RaceHubOS-Webinterface benötigt weiterhin WLAN/LAN für die externe Bedienung.

### UART-Pins (funktionierender Aufbau)

| Carrera PC-UNIT | Pegelwandler HV | Pegelwandler LV | ESP32 |
| --- | --- | --- | --- |
| TX (Ausgang) | HV1 | LV1 | **GPIO25 – RX2** |
| RX (Eingang) | HV2 | LV2 | **GPIO26 – TX2** |
| GND | GND | GND | GND |

Bei verifiziertem 5-V-UART-Pegel benötigt HV eine geregelte 5-V-Referenz, LV eine 3,3-V-Referenz. Alle Masseanschlüsse verbinden. Bei einem anderen CU-Pegel einen dazu passenden Wandler und Referenzspannungen vorsehen. Der ESP32 wird für den ersten Test separat über USB versorgt.

Die ursprünglich ausprobierten GPIO16/17 waren im konkreten Aufbau nicht verwendbar; bei ESP32-WROVER-Modulen können sie für PSRAM belegt sein. Mit GPIO25 für RX und GPIO26 für TX funktioniert die Bridge. Der UART ist auf 19200 Baud, 8N1 konfiguriert. In der Firmware wird `Serial2.begin(19200, SERIAL_8N1, RX_PIN, TX_PIN)` verwendet; der USB-Serial-Monitor läuft separat mit 115200 Baud.

### Firmware V3 aufspielen (VS Code / PlatformIO)

Das separate Firmware-Projekt `ESP32_BLE-Bridge_For_Carrera-digital` herunterladen und in VS Code öffnen. Dort muss `platformio.ini` zusammen mit den Verzeichnissen `src/` und `include/` liegen.

Verwendete Konfiguration:

```ini
[env:esp32dev]
platform = espressif32@6.10.0
board = esp32dev
framework = arduino
monitor_speed = 115200
upload_speed = 460800
build_flags =
    -D CARRERA_RX_PIN=25
    -D CARRERA_TX_PIN=26
    -D BRIDGE_VERBOSE_POLL=0
    -D CORE_DEBUG_LEVEL=1
    -D STATUS_LED_PIN=18
    -D STATUS_LED_BRIGHTNESS=40
    -D STATUS_LED_GRBW=1
```

ESP32 über ein USB-Datenkabel anschließen, die CU zunächst ausschalten, in PlatformIO **Build**, **Upload** und anschließend **Monitor** ausführen. Alternativ im PlatformIO-Terminal:

```bash
pio run
pio run -t upload
pio device monitor -b 115200
```

CU einschalten und ESP32 per EN-Taste neu starten. Der erfolgreiche Firmwaretest sollte sinngemäß Folgendes melden (die tatsächliche Versionsnummer und MAC-Adresse sind geräteabhängig):

```text
=== Carrera ESP32 BLE-UART bridge v3 ===
[UART] 19200 baud, 8N1, RX GPIO25, TX GPIO26
[CU] Firmware: 8339 (UART OK)
[BLE] Advertising payload confirmed (GAP status=0)
[BLE] Scan response confirmed (GAP status=0)
[BLE] Advertising START confirmed (GAP status=0)
[BLE] Advertising CONFIRMED: Control_Unit | MAC XX:XX:XX:XX:XX:XX
```

| USB-Serial-Monitor | Funktion |
| --- | --- |
| `v` | CU-Firmware erneut abfragen (nur bei getrennter BLE-Verbindung) |
| `a` | BLE-Zustand und Advertising-Statuscodes prüfen |

### RGBW-NeoPixel-Zustandsanzeige (V3)

Ein SK6812-kompatibler RGBW-Pixel wird an **GPIO18 (DIN)** angeschlossen. Bei einem 5-V-Pixel den Datenpegel über einen dafür geeigneten 3,3→5-V-Wandler erzeugen, ggf. mit einem Serienwiderstand nahe DIN. GND gemeinsam verbinden; VCC aus einer für den Pixel geeigneten geregelten Versorgung. Die LED ist keine Sicherheitsabschaltung.

| LED | Zustand |
| --- | --- |
| 🔴 Rot langsam blinkend | Keine gültige CU-Firmwareantwort / UART-Fehler bei der Versionsabfrage |
| 🔵 Blau langsam blinkend | CU-Firmware gültig, Advertising bestätigt, bereit für BLE-Verbindung |
| 🔵 Blau dauerhaft | BLE-Client verbunden, keine aktuelle UART-Aktivität |
| 🔵 Blau schnell blinkend | Laufender BLE-UART-Datenaustausch |
| Aus | Bei gültiger Firmware kurz während noch nicht bestätigtem Advertising / Neu-Advertising |

Die langsame Blink-Halbperiode beträgt 500 ms, die schnelle 75 ms. Aktivität wird 300 ms lang nach dem letzten relevanten Paket angezeigt; Rot hat Vorrang. Die Firmware verwendet RMT für die LED-Ausgabe, ohne blockierende Blink-Delays. Bei dieser RGBW-Konfiguration bleibt der Weiß-Kanal aus.

Die LED-Farbwerte sind 8 Bit (0–255). `STATUS_LED_BRIGHTNESS` ist in V3 als Buildparameter ausdrücklich auf **1 bis 255** begrenzt (Standard 40, 255 = maximale logische Helligkeit). Der Aus-Zustand wird durch Farbwert 0 erzeugt, nicht durch einen Buildparameter von 0. Mit `STATUS_LED_GRBW` wird die Farbreihenfolge angepasst. Beachte Stromaufnahme und die Spezifikation des konkreten RGBW-Pixels.

### BLE-Daten

| Parameter | Wert |
| --- | --- |
| Advertised Local Name | `Control_Unit` |
| GATT-Service | `39df7777-b1b4-b90b-57f1-7144ae4e4a6a` |
| Write-Characteristic | `39df8888-b1b4-b90b-57f1-7144ae4e4a6a` |
| Notify-Characteristic | `39df9999-b1b4-b90b-57f1-7144ae4e4a6a` |
| UART | 19200 / 8N1, GPIO25 RX, GPIO26 TX |

Die Bridge ist für einen BLE-Client gleichzeitig vorgesehen. Nach einem Verbindungsverlust beginnt das Advertising erneut. Es erfolgt kein automatischer Fahrzeugstopp durch die Bridge bei Verbindungsausfall.

### Gehäuse und CAD

Die Hardware ist in einem 3D-gedruckten Gehäuse untergebracht. Im separaten Firmware-/Hardwareprojekt befinden sich die Gehäuse- und Steckerteile im Ordner `hardware/` (u. a. Box, Deckel und Steckerbauteile). Die Gehäusedateien und Hardwarefotos sind nicht Teil dieses RaceHubOS-Patch-Repositories. Vor dem Druck die Maße für das eigene Board und den Stecker prüfen, einschließlich Kabelzugentlastung, Belüftung und Platz für die Stromversorgung.

Projektfotos und Schaltplan werden später in dieser Dokumentation ergänzt. Für Fotos ist beispielsweise ein Ordner `docs/images/` vorgesehen; erst nach dem Hinzufügen tatsächlicher Bilddateien entsprechende Markdown-Links setzen.

## Bluetooth unter Linux einrichten

BlueZ installieren (siehe Systempakete), Adapter einschalten und BLE-Advertising prüfen:

```bash
sudo systemctl enable --now bluetooth
sudo rfkill unblock bluetooth
bluetoothctl power on
bluetoothctl list
bluetoothctl show
bluetoothctl --timeout 15 scan le
```

Der eingeschaltete ESP32 sollte als `Control_Unit` erscheinen. Keine bestehende Verbindung zu einer Scanner-App oder einem anderen PC bestehen lassen. Eine manuelle Bluetooth-Kopplung ist für die Bridge nicht erforderlich.

### Noble-Berechtigung (wichtiger Schritt unter Linux)

RaceHubOS nutzt `@abandonware/noble`. Ein erfolgreicher BlueZ-Scan allein garantiert nicht, dass die Node.js-Anwendung den Bluetooth-Adapter öffnen darf. Bei der Fehlermeldung `noble warning: adapter state unauthorized` zuerst den tatsächlichen Node-Pfad prüfen:

```bash
command -v node
getcap "$(readlink -f "$(command -v node)")"
```

Falls keine entsprechenden oder anderen Linux-Capabilities vorhanden sind und Noble den Adapter nicht verwenden darf, die im Aufbau erfolgreiche Berechtigung setzen:

```bash
sudo setcap cap_net_raw+eip "$(readlink -f "$(command -v node)")"
getcap "$(readlink -f "$(command -v node)")"
```

Erwartet: `cap_net_raw=eip`. Bereits vorhandene andere Capabilities nicht ungeprüft überschreiben.

> [!CAUTION]
> Diese Capability gilt für **alle** Programme, die diese Node-Binärdatei benutzen, auch außerhalb von Bluetooth. Nur auf einem vertrauenswürdigen System mit vertrauenswürdigem Code setzen. RaceHubOS weiterhin als normaler Benutzer betreiben, nicht per `sudo npm start`. Wird Node aktualisiert, den tatsächlichen Pfad und die Capability danach kontrollieren. Für den reinen USB-UART-Betrieb ist diese zusätzliche Bluetooth-Berechtigung nicht erforderlich.

Manueller Teststart (nur wenn kein anderer RaceHubOS-Prozess läuft):

```bash
cd "$HOME/RaceHubOS"
NOBLE_HCI_DEVICE_ID=0 NOBLE_REPORT_ALL_HCI_EVENTS=1 npm start
```

`0` bezeichnet den ersten HCI-Adapter (`hci0`); bei mehreren Adaptern passend wählen. Die zusätzlichen HCI-Events waren im getesteten Ablauf hilfreich, ersetzen aber keine Zugriffsrechte.

## RaceHubOS einrichten und Rennen fahren

### Control Unit verbinden

1. CU und ggf. ESP32 einschalten (UART-Firmwareprüfung muss erfolgreich sein).
2. RaceHubOS im Browser öffnen, **Einstellungen → Control Unit → Nach einer Control Unit suchen**.
3. Bei BLE den Eintrag **Control Unit** (Advertising-Name `Control_Unit`) auswählen; bei Kabel die USB-Geräteadresse wählen.
4. Verbindung herstellen und Status prüfen.
5. **Automatisch verbinden** aktivieren, wenn die zuletzt verwendete CU beim nächsten Start wiederverwendet werden soll. Die CU/Bridge bereits vor dem Serverstart einschalten; bei einem erfolglosen initialen Verbindungsversuch ggf. erneut suchen und verbinden.

### Erste Runden

1. Strecke, Fahrer und Fahrzeuge in der RaceHubOS-Oberfläche anlegen.
2. Fahrzeug-/Regleradressen den richtigen Fahrern zuordnen.
3. **Freies Fahren → Freies Training** und eine Sitzung starten.
4. Wenn „CU angehalten“ erscheint, bei sicher freier Strecke **CU fortsetzen** bzw. die physische START-Taste der CU verwenden.
5. Die Start-/Ziellinie passieren. Nach der Referenzdurchfahrt werden die weiteren vollständigen Runden und Rundenzeiten erfasst.
6. Nach Bedarf Qualifikation, Rennen und weitere vorhandene RaceHubOS-Funktionen verwenden.

Für den ersten Funktionstest Strecke freihalten und die Gasregler loslassen. Die physische CU muss bei Bedarf unmittelbar bedienbar bleiben. Die Software bzw. Bridge ersetzt keine eigenständige Sicherheitsfunktion.

## Raspberry Pi als automatische Rennzentrale

Ziel: Pi einschalten, automatisch anmelden, RaceHubOS starten, auf die Webanwendung warten und auf dem Fernseher automatisch die Rennansicht im Vollbild öffnen. Die eigentliche Rennsteuerung kann parallel an einem mobilen Gerät erfolgen.

### 1. RaceHubOS als systemd-Dienst

Den manuell mit `npm start` gestarteten Server zuerst mit `Strg+C` beenden, damit Port 3000 frei ist. Der Dienst läuft als normaler Benutzer und benötigt eine funktionierende RaceHubOS-Installation unter `~/RaceHubOS`.

Folgender Block erstellt die tatsächlich verwendete Dienstkonfiguration mit automatisch angepassten Benutzer- und Pfadangaben. Als normaler Installationsbenutzer ausführen (nicht aus einer Root-Shell). Bei abweichendem Anwendungsordner zuerst `RACEHUB_DIR` ändern.

```bash
RACEHUB_DIR="$HOME/RaceHubOS"
NODE_DIR="$(dirname "$(command -v node)")"
NPM_BIN="$(command -v npm)"

sudo tee /etc/systemd/system/racehubos.service >/dev/null <<UNIT
[Unit]
Description=RaceHubOS Carrera Race Management
After=network.target bluetooth.service hciuart.service
Wants=bluetooth.service

[Service]
Type=simple
User=$USER
WorkingDirectory=$RACEHUB_DIR
Environment=PATH=$NODE_DIR:/usr/local/bin:/usr/bin:/bin
Environment=NOBLE_HCI_DEVICE_ID=0
Environment=NOBLE_REPORT_ALL_HCI_EVENTS=1
ExecStart=$NPM_BIN start
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
UNIT
```

Der Pi-Aufbau verwendete `~/RaceHubOS` und `/usr/local/bin/npm`; der Block berücksichtigt den jeweiligen normalen Installationsbenutzer. Für einen Benutzer mit abweichendem Node-Setup den Pfad zuvor kontrollieren. `hciuart.service` wird auf dem Pi für den internen Bluetooth-Adapter verwendet; die Reihenfolge ist optional, wenn es diese Unit auf einem anderen Linux-System nicht gibt.

Aktivieren und starten:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now racehubos.service
systemctl status racehubos.service --no-pager -l
```

Live-Protokoll und Kontrolle:

```bash
sudo journalctl -u racehubos.service -f
# Strg+C beendet nur die Logansicht, nicht den Dienst.
curl -I --max-time 5 http://localhost:3000
```

Erwartet: `HTTP/1.1 200 OK` und im Backend-Log sinngemäß `WebSocket: Ready` sowie `Frontend: Serving build`. `active (running)` alleine bedeutet noch nicht, dass der HTTP-Port bereits bereit ist. Gerade beim erstmaligen Start kann dies etwas dauern.

### 2. Automatische Anmeldung und Bildschirmschoner

```bash
sudo raspi-config
```

In der Konfiguration (Menübeschriftung kann je nach OS-Version variieren):

- **System Options → Boot / Auto Login:** Desktop als Startziel, automatische Anmeldung des Installationsbenutzers aktivieren.
- **Display Options → Screen Blanking:** deaktivieren.

Falls `raspi-config` nach einem Neustart fragt und der beschriebene Pi betroffen ist, diesen ablehnen und später kontrolliert herunterfahren und kalt starten. Kein `sudo`- oder Login-Passwort in das Kiosk-Skript schreiben. Die automatische Desktop-Anmeldung ist für die dedizierte Rennzentrale gedacht; Personen mit physischem Zugang können dadurch auf das Gerät zugreifen.

### 3. Bildschirmauflösung 720p

In Raspberry Pi OS am angeschlossenen Fernseher die Bildschirmkonfiguration im Control Centre bzw. in den Anzeigeeinstellungen öffnen. Den aktiven HDMI-Ausgang auf **1280 × 720** einstellen, wenn dieser Modus vom Fernseher unterstützt wird. Bei Bedarf 50 oder 60 Hz gemäß TV-Unterstützung und im Fernseher Overscan/Bildformat kontrollieren. In Chromium kann die Zoomstufe angepasst werden, falls die Rennansicht auf 720p zu groß ist.

### 4. Chromium-Kiosk mit Bereitschaftsprüfung

Im getesteten Raspberry Pi OS Trixie läuft der Desktop unter **Labwc (Wayland)**. Das Skript wartet auf einen erreichbaren RaceHubOS-Webserver und öffnet anschließend den Browser im Kiosk-Profil. Der Parameter `--password-store=basic` verhindert in dieser Installation die GNOME-Keyring-Passwortabfrage. Keine persönlichen Zugangsdaten in diesem dedizierten Profil speichern; die Schutzwirkung des System-Schlüsselbunds wird für dieses Profil nicht genutzt.

```bash
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/racehub-kiosk.sh" <<'SCRIPT'
#!/bin/bash

exec >> "$HOME/racehub-kiosk.log" 2>&1
printf '\n=== Kiosk-Start: %s ===\n' "$(date)"
echo "DISPLAY: ${DISPLAY:-}"
echo "WAYLAND_DISPLAY: ${WAYLAND_DISPLAY:-}"

BROWSER="$(command -v chromium || command -v chromium-browser || true)"
if [ -z "$BROWSER" ]; then
    echo "FEHLER: Chromium ist nicht installiert."
    exit 1
fi

echo "Warte auf RaceHubOS..."
until curl -fsS --max-time 2 http://127.0.0.1:3000/ >/dev/null 2>&1; do
    sleep 3
done

echo "RaceHubOS bereit: $(date)"
echo "Starte Chromium..."
exec "$BROWSER" \
    --kiosk \
    --password-store=basic \
    --noerrdialogs \
    --no-first-run \
    --disable-session-crashed-bubble \
    --user-data-dir="$HOME/.config/chromium-racehub" \
    http://localhost:3000/race
SCRIPT
chmod +x "$HOME/.local/bin/racehub-kiosk.sh"
```

`/race` ist die vorhandene Freies-Fahren-/Rennansicht von RaceHubOS 1.37.0, kein neu implementiertes ausschließliches Zuschauerdisplay. Falls beim Start eine andere Ansicht erwünscht ist, die entsprechende URL im Skript ändern.

### 5. Labwc-Autostart aktivieren

Vorhandene Einträge in `~/.config/labwc/autostart` erhalten. Der Eintrag soll nur einmal vorhanden sein und im Hintergrund ausgeführt werden:

```bash
mkdir -p "$HOME/.config/labwc"
touch "$HOME/.config/labwc/autostart"
KIOSK_ENTRY='"$HOME/.local/bin/racehub-kiosk.sh" &'
if ! grep -vE '^[[:space:]]*#' "$HOME/.config/labwc/autostart" | grep -Fq 'racehub-kiosk.sh'; then
    printf '\n%s\n' "$KIOSK_ENTRY" >> "$HOME/.config/labwc/autostart"
fi
```

Wenn die Datei bereits einen älteren Eintrag mit absolutem Pfad zu `racehub-kiosk.sh` enthält, diesen **nicht zusätzlich** eintragen; vorhandenen Eintrag beibehalten oder durch die neue Zeile ersetzen. Nicht blind die ganze Autostart-Datei überschreiben. Durch erneute grafische Anmeldung oder den nächsten Kaltstart wird diese Konfiguration ausgeführt.

Manueller Test im Terminal des angemeldeten Pi-Desktops (nicht als Root):

```bash
"$HOME/.local/bin/racehub-kiosk.sh"
```

Bei einem normalen SSH-Terminal fehlen unter Umständen die grafischen Sitzungsvariablen; deshalb wird der dauerhafte Kiosk aus dem Labwc-Autostart gestartet. Prüfen:

```bash
cat "$HOME/racehub-kiosk.log"
pgrep -a labwc
pgrep -a chromium
```

### 6. Vollständigen Startablauf testen

Da im konkreten Pi-4-Aufbau `sudo reboot` nicht zuverlässig zu einem erneuten Start führt, empfiehlt sich hier für den ersten Gesamttest ein **kontrolliertes Herunterfahren und anschließender Kaltstart**:

```bash
sudo poweroff
```

Erst wenn der Pi vollständig heruntergefahren ist (keine weitere Speicheraktivität), die Stromversorgung trennen und wieder einschalten. Nicht während des Betriebs oder eines Firmware-Updates ausschalten. Der Server startet aufgrund der aktivierten systemd-Unit automatisch; Chromium wartet auf dessen HTTP-Bereitschaft. Für die automatische BLE-Verbindung die CU und Bridge bereits einschalten. Nach Aufbau der Verbindung ist die Rennansicht auf dem TV verfügbar.

Wenn ein anderer Raspberry Pi zuverlässig neu startet, kann dort ein normaler `sudo reboot` verwendet werden. Die hier beschriebene Hardware-Reset-Einschränkung ist nicht Voraussetzung der Installation und auch kein allgemeines Verhalten aller Raspberry Pi 4.

## Rennsteuerung über Smartphone oder Tablet

Alle Geräte müssen den Raspberry Pi im gleichen vertrauenswürdigen Netzwerk erreichen können. Ermittle seine Adresse auf dem Pi:

```bash
hostname -I
```

Auf dem Smartphone, Tablet oder Laptop im Browser öffnen:

```text
http://carrera-racehub.local:3000
```

Falls der Hostname vom Gerät nicht aufgelöst wird, stattdessen die tatsächliche lokale IPv4-Adresse verwenden, z. B. `http://192.168.1.50:3000`. Im Router kann eine DHCP-Reservierung sinnvoll sein, damit die Adresse dauerhaft gleich bleibt.

Die Geräte verwenden dieselbe serverseitige Rennverwaltung und Datenbank. Die Anzeige auf dem TV und die Bedienung am anderen Gerät können parallel erfolgen; bestimmte lokale UI-Einstellungen eines Browsers sind nicht zwangsläufig browserübergreifend synchron. **Nur RaceHubOS auf dem Pi verbindet sich mit der CU/ESP32-Bridge** – das Smartphone muss nicht separat per BLE gekoppelt werden.

Keine Portweiterleitung aus dem Internet konfigurieren. Die Anwendung und BLE-Bridge sind für ein vertrauenswürdiges lokales Netzwerk bzw. den unmittelbaren Rennbetrieb vorgesehen, nicht für eine ungeschützte Internetveröffentlichung. Verbindungen oder Änderungen durch unbefugte Teilnehmer vermeiden, Geräte bei Nichtgebrauch ausschalten.

## Betrieb, Datensicherung und Updates

### Wichtige Kommandos

| Aufgabe | Befehl |
| --- | --- |
| Dienststatus | `systemctl status racehubos.service --no-pager -l` |
| Serverlog | `sudo journalctl -u racehubos.service -b -n 100 --no-pager` |
| Dienst starten | `sudo systemctl start racehubos.service` |
| Dienst stoppen | `sudo systemctl stop racehubos.service` |
| Nur RaceHubOS neu starten | `sudo systemctl restart racehubos.service` |
| HTTP prüfen | `curl -I --max-time 5 http://localhost:3000` |
| Kiosk-Log | `cat ~/racehub-kiosk.log` |
| Pi herunterfahren | `sudo poweroff` |

Ein RaceHubOS-Dienstneustart erfordert keinen Neustart des gesamten Raspberry Pi. Chromium bleibt dabei geöffnet und muss ggf. die Seite neu laden.

### Renn- und Systemdaten sichern

Die standardmäßige SQLite-Datenbank befindet sich bei dieser RaceHubOS-Version unter `~/RaceHubOS/packages/backend/prisma/dev.db`; ein individuell gesetzter Wert für `DATABASE_URL` kann den Speicherort ändern. Sichern sollte man die Datenbank, Konfiguration, ggf. eigene Add-ons und den Quellcode samt Modifikationen. Eine konsistente Kopie im angehaltenen Zustand ist für die Wartung zuverlässig:

```bash
sudo systemctl stop racehubos.service
mkdir -p "$HOME/racehub-backups"
cp -a "$HOME/RaceHubOS/packages/backend/prisma" \
   "$HOME/racehub-backups/prisma-$(date +%Y%m%d-%H%M%S)"
sudo systemctl start racehubos.service
```

Bei abweichender Datenbankkonfiguration auch deren tatsächlichen Speicherort sichern. RaceHubOS erstellt außerdem vor versionsbedingten Migrationen eigene Datenbank-Backups. Für eine vollständige Rettung der Rennzentrale ein Image der gesamten MicroSD auf dem Laptop anlegen, nachdem der Pi kontrolliert ausgeschaltet wurde. Die Karte nicht während eines laufenden Schreibvorgangs entfernen. Das Image enthält möglicherweise persönliche Renndaten und Systemzugangsdaten und ist nicht für das öffentliche GitHub-Repository gedacht.

### Updates / Rückbau des UART-Patches

- Upstream-Updates können den Patch-Kontext ändern; Kompatibilität immer zuerst prüfen. Das Basisprojekt bleibt auf der dokumentierten Version 1.37.0, bis ein neuer kompatibler Patch verfügbar ist.
- Nicht ungeprüft den neuesten Upstream-Branch über die lokale Installation kopieren.
- Nach einem Node.js-Update den Native-Addon-Build und die BLE-Capability prüfen.
- `npm install --include=dev` und `npm run build` bei erforderlichen Frontend-Neubauten verwenden. Normale npm-Warnungen nicht mit einem tatsächlichen Installationsfehler verwechseln.

Falls der UART-Patch entfernt werden soll, zuerst Server stoppen und Daten sichern. `PATCH_DIR` muss auf den tatsächlichen entpackten Patch-Ordner zeigen:

```bash
PATCH_DIR="$HOME/APP_RaceHubOS_with_UART-Support_For_Carrera-digital-main"
cd "$HOME/RaceHubOS"
git apply --reverse --check "$PATCH_DIR/racehubos-uart.patch"
```

Nur wenn die Prüfung erfolgreich ist:

```bash
git apply --reverse "$PATCH_DIR/racehubos-uart.patch"
npm uninstall -w @racehubos/backend serialport
```

Die `serialport`-Abhängigkeit nur entfernen, wenn sie nicht von anderen eigenen Änderungen genutzt wird. Bei späteren Änderungen an npm-Dateien die vom Installer erstellten Sicherungen nicht blind zurückkopieren. Gespeicherte USB-Verbindungen vor dem Rückbau ggf. in den Einstellungen vergessen, da ungepatchtes RaceHubOS die USB-Adresse nicht kennt.

## Fehlersuche

| Fehlerbild | Ursache / Maßnahme |
| --- | --- |
| Qt `could not connect to display`, `xcb` | Grafisches Programm wurde ohne Desktop-Sitzung gestartet. Über SSH z. B. `picocom`/`minicom` (bei Bedarf per apt installieren) verwenden oder PlatformIO-Monitor am Entwickler-PC. Für Kiosk den Labwc-Autostart nutzen. |
| UART-Monitor zeigt `<break>` | Falsche Signalpegel, Masse, Pinbelegung oder 19200/8N1 prüfen; kein RS-232-Pegel. CU und ESP32 getrennt testen. |
| `[CU] No valid firmware reply; RX bytes: 0` | CU einschalten, TX/RX kreuzen, gemeinsame Masse und HV/LV-Referenzen des Levelshifters prüfen. GPIO25/26 und `Serial2.begin` verifizieren. |
| ESP32-Loopback ohne Empfang | Nur bei elektrisch getrennter CU testen; ESP32-GPIO-Ausgang direkt an den vorgesehenen RX-Eingang und korrekte physische Pins prüfen. Ein `v`-Firmwaretest ist kein Loopback-Test, da ein Echo keine gültige CU-Firmwareantwort ist. |
| ESP32 zeigt Advertising-Start, aber nicht sichtbar | BLE-Scan mit `bluetoothctl` oder BLE-Scanner-App; kein klassisches Pairing erforderlich. V2/V3 bestätigt Advertising-Payload und Scan Response getrennt. |
| Smartphone und `bluetoothctl` finden `Control_Unit`, RaceHubOS nicht | Noble-Zugriffsrechte und HCI-Adapter prüfen; siehe [Bluetooth unter Linux](#bluetooth-unter-linux-einrichten). |
| `adapter state unauthorized` | Die Berechtigung des tatsächlich benutzten Node-Binaries prüfen, ggf. `cap_net_raw` wie dokumentiert setzen. |
| `org.bluez.Error.NotReady` | `sudo rfkill unblock bluetooth`, `bluetoothctl power on`, Zustand mit `bluetoothctl show` prüfen. |
| USB `ENOENT ... /dev/ttyUSB0` | Port nicht mehr vorhanden. Neu suchen und gespeicherten alten Eintrag ggf. vergessen. |
| USB `Permission denied` | `dialout`-Gruppenzugehörigkeit des Service-Benutzers prüfen; neu anmelden bzw. Dienst neu starten. |
| USB-Port belegt | `sudo fuser -v /dev/ttyUSB0`, Serial Monitor/zweiten Server geordnet beenden. |
| `EADDRINUSE: address already in use :::3000` | Ein Server läuft bereits auf Port 3000. `ss -ltnp 'sport = :3000'` und `systemctl status racehubos.service` prüfen; nicht zusätzlich `npm start` ausführen. |
| `vite: not found` | In `~/RaceHubOS` `npm install --include=dev --no-audit --no-fund` ausführen, anschließend `npm run build`. |
| PlatformIO bleibt bei `Linking ... firmware.elf` stehen | Warten und Build-Fortschritt prüfen; beim wiederholt hängenden Build ggf. `pio run -t clean` und neu kompilieren. Upload ist ein eigener Schritt. |
| Training startet und zeigt `CU angehalten` | CU-Zustand und Fahrzeugzuordnung prüfen; bei freier Strecke **CU fortsetzen** oder physische START-Taste nutzen. |
| Desktop erscheint, aber kein RaceHubOS auf TV | Backend-Dienststatus, Journal und `curl http://localhost:3000` prüfen. Das Kiosk-Skript wartet absichtlich auf HTTP. |
| `exec: chromium: not found` | `command -v chromium` bzw. `chromium-browser` prüfen, auf Raspberry Pi OS Chromium installieren. |
| „Choose password for new keyring“ | Kiosk-Profil mit `--password-store=basic` starten. Keine persönlichen Passwörter im Kiosk-Profil speichern. |
| Fernseher blau, Pi nur rote LED nach `sudo reboot` | Siehe bekannte Pi-Neustart-Einschränkung unten; prüfen, ob SSH weiterhin erreichbar ist. |

### Diagnosekommandos

```bash
# Server und Netzwerk
systemctl status racehubos.service --no-pager -l
sudo journalctl -u racehubos.service -b -n 100 --no-pager
curl -I --max-time 5 http://localhost:3000
ss -ltnp 'sport = :3000'

# Bluetooth und seriell
bluetoothctl list
bluetoothctl show
rfkill list bluetooth
getcap "$(readlink -f "$(command -v node)")"
ls -l /dev/ttyUSB* /dev/ttyACM* 2>/dev/null

# Desktop / Kiosk
cat "$HOME/racehub-kiosk.log"
pgrep -a labwc
pgrep -a chromium

# Nur auf Raspberry Pi
vcgencmd get_throttled
vcgencmd measure_temp
vcgencmd bootloader_version
```

### Optional: manuell über die lokale API verbinden

Wenn das BLE-Gerät in der Umgebung bekannt ist, kann der Backend-Verbindungsversuch über die vorhandene API angestoßen werden. Ersetze die Platzhalteradresse durch die tatsächliche BLE-MAC-Adresse (in Kleinbuchstaben):

```bash
curl -X POST http://localhost:3000/api/bluetooth/connect \
  -H 'Content-Type: application/json' \
  -d '{"address":"xx:xx:xx:xx:xx:xx"}'
```

Dies umgeht keine Bluetooth-Berechtigungen oder elektrische Firmwareprüfung. Für den Simulator ist entsprechend `SIMULATOR` als Adresse vorgesehen; bevorzugt die Oberfläche nutzen.

### Bekannte Neustart-Einschränkung des eingesetzten Raspberry Pi 4

Der hier eingesetzte Raspberry Pi startet aus einem Kaltstart zuverlässig mit funktionierendem Kiosk, bleibt jedoch bei `sudo reboot` nach dem Herunterfahren ohne HDMI-Signal und mit dauerhaft roter Power-LED stehen. Nach Trennen und erneutem Anschließen der Stromversorgung startet er wieder normal. Der EEPROM-Bootloader wurde von 08.05.2025 auf 17.11.2026 aktualisiert; das Problem blieb bestehen. Im letzten protokollierten Versuch erreichte systemd das Reboot-Ziel, synchronisierte die Dateisysteme und beendete das Journal. Die genaue Ursache des anschließenden Ausfalls ist **nicht geklärt**. Die RaceHubOS-Anwendungsfunktion ist im normalen Betrieb nicht betroffen.

Ein Workaround ist das kontrollierte Herunterfahren über `sudo poweroff` und der anschließende Kaltstart nach vollständigem Herunterfahren. Ein einzelner normaler RaceHubOS-Serverneustart kann stattdessen per `sudo systemctl restart racehubos.service` erfolgen. Weitere Kernel- oder EEPROM-Änderungen wurden bewusst nicht vorgenommen. Dies ist eine bekannte Einschränkung dieses konkreten Pi-Aufbaus, keine notwendige Konfigurationsmaßnahme für andere Geräte.

Für eine spätere Diagnose kann das Systemjournal dauerhaft (mit begrenzter Größe) gespeichert werden:

```bash
sudo mkdir -p /etc/systemd/journald.conf.d /var/log/journal
printf '[Journal]\nStorage=persistent\nSystemMaxUse=100M\n' | \
  sudo tee /etc/systemd/journald.conf.d/persistent.conf
sudo systemd-tmpfiles --create --prefix /var/log/journal
sudo systemctl restart systemd-journald
sudo journalctl --flush
sudo journalctl --list-boots
```

Nach einem späteren Neustart: `sudo journalctl -b -1 -n 100 --no-pager`. Bei Bedarf zunächst ein anderes SD-Image auf einer **separaten** Karte ausprobieren, nicht die funktionierende Karte überschreiben.

## Tests und bekannte Einschränkungen

| Bereich | Ergebnis (Entwicklungsstand) |
| --- | --- |
| Patch-Kompatibilität mit dem vorgesehenen Quellarchiv | Geprüft |
| USB-UART-Treiber mit virtueller serieller Schnittstelle (PTY) | Bestanden |
| Gezielte Backend-Test-Suites | 105/105 Tests bestanden |
| Gesamter Backend-Testlauf | 900/910 Tests bestanden; dieselben zehn Add-on-Loader-Fehler auch im ungeänderten Ausgangsstand |
| ESP32-Firmware V2/V3 | Erfolgreich kompiliert; Protokolltest und V3-LED-Zustandstests bestanden |
| Reale CU 30352, USB und BLE | Funktionierender Aufbau mit Digital 132 |
| Pi 4 Kiosk und Netzwerkzugriff | In Betrieb; Einschränkung beim Hardware-Neustart siehe oben |

Die Zahlen beschreiben den überprüften Entwicklungsstand, keinen aktuellen CI-Lauf. Die V3-LED ist im Aufbau vorhanden und in Betrieb; nicht jede LED-Fehlersituation wurde separat elektrisch verifiziert. Die Patch-Software ist für Linux gedacht. Digital 124, weitere CU-Varianten und andere Raspberry-Pi-Modelle sind mit diesem Komplettaufbau nicht separat validiert.

### Technische Basis und Entwicklung

RaceHubOS verwendet React, Vite, Tailwind CSS und Socket.IO im Frontend sowie Node.js, Express, Socket.IO, Prisma und SQLite im Backend. Der Patch ergänzt den SerialPort-Transport (13.0.0) und bindet diesen in die bestehende Carrera-Protokollverarbeitung ein. Die UART-Geräte werden ausschließlich auf Linux über `/dev/ttyUSB*` und `/dev/ttyACM*` enumeriert.

Durch den Patch hinzugefügte bzw. geänderte Dateien **im installierten RaceHubOS-Quellbaum**:

```text
packages/backend/src/services/serial.js
packages/backend/src/services/controlUnit.js
packages/backend/src/routes/bluetooth.js
packages/backend/src/__tests__/serial.test.js
packages/backend/src/__tests__/controlUnit.test.js
packages/backend/src/__tests__/bluetoothRoutes.test.js
```

Die BLE-Verarbeitung bleibt in `packages/backend/src/services/ble.js`. Die gemeinsame Rennlogik bleibt erhalten. Der Patch enthält keine separate neue Benutzeroberfläche; die bestehende Geräteliste zeigt den neuen USB-Transport an.

Gezielte Tests im gepatchten RaceHubOS-Projekt:

```bash
cd "$HOME/RaceHubOS"
npm run test -w @racehubos/backend -- \
  serial.test.js ble.test.js controlUnit.test.js \
  bluetoothRoutes.test.js configRoutes.test.js syncService.test.js
```

### Geplante Dokumentation / mögliche Erweiterungen

- [ ] Fotos der kompletten Rennzentrale und Hardware in `docs/images/` ergänzen
- [ ] Verifizierten Schalt- und Verdrahtungsplan mit Steckerorientierung hinzufügen
- [ ] Digital 124 und weitere CU-Firmwarevarianten praktisch testen
- [ ] Optionales, separat optimiertes Zuschauerdisplay für 720p
- [ ] Ursache des Pi-Neustartproblems bei Gelegenheit isoliert untersuchen

## Lizenz und Danksagung

RaceHubOS steht unter der **GNU Affero General Public License, Version 3 oder später (AGPL-3.0-or-later)**. Der UART-Patch ist eine Änderung am ursprünglichen Projekt und verwendet dieselbe Lizenz, siehe [LICENSE](LICENSE). Bei Weitergabe des gepatchten RaceHubOS-Quellbaums die ursprünglichen Lizenzdateien, Quellcodehinweise und Credits einschließlich der dortigen `THIRD_PARTY_NOTICES.md` beibehalten. Die separat veröffentlichte ESP32-Firmware und die CAD-Dateien richten sich nach den Lizenzangaben ihres eigenen Repositories.

Ein großes Dankeschön an die Entwickler des ursprünglichen RaceHubOS-Projekts, **Anselme Schneider** und **Romain Danna**, sowie an die Slotcar-Community für ihre Arbeit an der Carrera-Protokolldokumentation.

### Referenzen

- [RaceHubOS – Originalprojekt](https://github.com/AnselmeSDR/RaceHubOS)
- [RaceHubOS – verwendeter Quellstand 1.37.0](https://github.com/AnselmeSDR/RaceHubOS/tree/3cda66b4728ecaf1cf8cb07b433e89e8d5f734e4)
- [carreralib – Thomas Kemmer](https://github.com/tkem/carreralib)
- [OpenLap – Thomas Kemmer](https://github.com/tkem/openlap)
- [Redlich Electronics – PC-UNIT-Schnittstelle](https://www.redlichelectronics.de/pc-unit.html)
- [Noble – Linux-BLE-Berechtigungen](https://github.com/abandonware/noble)
- [Chromium – Linux Password Storage](https://chromium.googlesource.com/chromium/src/+/main/docs/linux/password_storage.md)
- [Raspberry Pi OS und Raspberry Pi Imager](https://www.raspberrypi.com/software/)
- [Raspberry Pi – Dokumentation](https://www.raspberrypi.com/documentation/)
- [PlatformIO](https://platformio.org/)

RaceHubOS Extended ist ein inoffizielles DIY-Community-Projekt und steht nicht in Verbindung mit Carrera. Die Markennamen dienen ausschließlich der Beschreibung der Kompatibilität. Hardwareänderungen und Betrieb erfolgen in eigener Verantwortung.

**Viel Spaß beim Rennen! 🏎️🏁**
