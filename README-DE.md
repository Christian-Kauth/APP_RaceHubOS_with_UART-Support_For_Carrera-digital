# RaceHubOS 1.37.0 – USB-UART-Erweiterung für Linux

**Basis:** vom Benutzer bereitgestelltes RaceHubOS-Quellarchiv, Version 1.37.0,
Commit 3cda66b4728ecaf1cf8cb07b433e89e8d5f734e4. Dies ist ein inoffizieller
Patch, kein offizielles RaceHubOS-Release. Das bestehende AGPL-3.0-or-later
Lizenzmodell des Projekts gilt auch für den Patch.

## Was wird hinzugefügt?

* USB-Seriell-Geräte unter Linux (/dev/ttyUSB* und /dev/ttyACM*) erscheinen bei
  der bisherigen Gerätesuche. Die Suche selbst sendet keine Daten an Geräte.
* Erst nach Auswahl eines Geräts wird es exklusiv geöffnet (19200 Baud, 8N1,
  keine Flusssteuerung); RaceHubOS wartet auf eine gültige Firmware-Antwort.
* Der UART-Treiber verwendet die bestehende Carrera-Protokoll-, Renn- und
  Rundenzeitenlogik. Bluetooth und Simulator bleiben erhalten.
* Die bisherige Einstellung „Automatisch verbinden“ kann den zuletzt
  verwendeten USB-Pfad beim Serverstart wiederverwenden. Nach Abziehen des
  Kabels muss das Gerät erneut verbunden werden. Wechseln USB-Gerätenummern,
  bitte erneut suchen und den richtigen Anschluss auswählen.
* Es gibt keine automatische Firmware-Aktualisierung der CU.

## Vor dem Anschluss

Nur einen zum gemessenen TTL-Pegel passenden FTDI-Adapter (kein RS232)
verwenden. TX der CU an RX des Adapters, RX der CU an TX des Adapters, GND an
GND – ausschließlich bei verifizierter Pinbelegung. Keine Versorgungspins
zwischen CU und USB-Adapter verbinden. Die Trafospannung der CU darf nicht
an UART-Pins gelangen. Die Software kann falsche Verkabelung, Pegelprobleme
oder eine defekte CU nicht korrigieren.

An die CU nur den dafür vorgesehenen Port anschließen. Andere serielle
Geräte werden bei der Suche zwar aufgelistet, sind aber keine Control Units.

## Installation

1. RaceHubOS beenden (bei manuell gestartetem Server Strg+C im Serverterminal;
   bei systemd den dazugehörigen Dienst stoppen). Picocom, Minicom und andere
   Programme schließen, die die serielle Schnittstelle geöffnet haben.
2. ZIP entpacken und in den entpackten Ordner wechseln.
3. Als Benutzer chris, **ohne sudo**, ausführen:

       bash install.sh "$HOME/RaceHubOS"

   Der Installer prüft Version und Patch-Kompatibilität, sichert die npm-Dateien,
   installiert serialport@13.0.0 und spielt den Quellcode-Patch ein. Ein
   Frontend-Neubau ist nicht nötig. Es werden keine Datenbanken gelöscht oder
   überschrieben. Falls das Skript bei npm abbricht, steht die Quelle noch
   unverändert da; die npm-Dateien wurden vorher gesichert.

4. Optional vor dem Start der Rennsoftware den separaten Test ausführen:

       node check-cu.mjs "$HOME/RaceHubOS" /dev/ttyUSB0

   Die CU einschalten und auf die Firmware-Antwort warten. Der Test sendet nur
   die Versionsabfrage und schließt anschließend den Port.

5. RaceHubOS starten:

       cd ~/RaceHubOS
       npm start

   Bei installiertem systemd-Dienst stattdessen den bestehenden Dienst starten.
   Im Browser die zuvor verwendete RaceHubOS-Adresse öffnen.
6. In den Einstellungen bei den Geräten auf „Suchen“ klicken (die Suche nach
   einem BLE-Gerät kann wie bisher bis zu ca. 15 Sekunden dauern). Danach
   „Control Unit (USB – /dev/ttyUSB0)“ auswählen und verbinden.

## Fehlersuche

    ls -l /dev/ttyUSB* /dev/ttyACM* 2>/dev/null
    groups
    sudo fuser -v /dev/ttyUSB0

* No valid CU firmware reply ... RX: 0 bytes: CU antwortet nicht. Versorgung,
  gemeinsame Masse, TX/RX, korrekten Port und TTL-Signalpegel überprüfen.
* RX: ... bytes, first bytes: ...: Es kamen Daten an, aber keine gültige
  Versionsantwort. Auch die früheren <break>-Meldungen können auf ein
  elektrisches Problem hindeuten; zuerst Pinbelegung und Pegel prüfen.
* Permission denied: dialout-Mitgliedschaft und den Benutzer des laufenden
  RaceHubOS-Dienstes prüfen.
* Resource temporarily unavailable / Cannot lock port: andere Software hat
  den Port geöffnet. Das Programm ordnungsgemäß beenden; nicht blind Prozesse
  abschießen.
* No such file or directory: Schnittstelle hat sich geändert. Erneut suchen.

Keine echten Fahrzeuge auf der Bahn lassen, wenn erstmals schreibende
Funktionen wie Start oder Geschwindigkeitsänderung ausprobiert werden.

## Rückgängig machen

RaceHubOS zunächst beenden; dann aus dem entpackten Patchordner:

    cd ~/RaceHubOS
    git apply --reverse --check /PFAD/ZUM/RaceHubOS-UART-1.37.0/racehubos-uart.patch
    git apply --reverse /PFAD/ZUM/RaceHubOS-UART-1.37.0/racehubos-uart.patch
    npm uninstall -w @racehubos/backend serialport

/PFAD/ZUM/ ist durch deinen tatsächlichen Pfad zum entpackten ZIP zu ersetzen.
Das Entfernen der npm-Abhängigkeit ist nur erforderlich, wenn sie nicht von
einer anderen eigenen Erweiterung verwendet wird. Der Installer gibt den Pfad
seiner npm-Dateisicherung aus. Falls du später weitere Änderungen an diesen
Dateien vorgenommen hast, die Sicherung nicht blind zurückkopieren.
Vor dem Rückbau ggf. in den Einstellungen die automatische Verbindung
deaktivieren und den gespeicherten USB-Eintrag vergessen, da ältere Versionen
die USB-Adresse nicht kennen.

## Tests und Grenzen

Die sechs gezielten Backend-Test-Suites sind bestanden (105 Tests). Auch ein
Test mit dem echten SerialPort-Treiber gegen eine virtuelle serielle
Schnittstelle (PTY) war erfolgreich. Im gesamten Backend-Testlauf waren 900
von 910 Tests erfolgreich. Die zehn Fehler betreffen ausschließlich die
Addon-Loader-Tests; exakt dieselben zehn Tests scheiterten auch in einer
separaten Prüfung des unveränderten Quellarchivs. Eine
Carrera Control Unit / ein FT232 war im Testsystem nicht physisch verfügbar.
Die tatsächliche Firmware- und Kabelkompatibilität muss vor Ort geprüft werden.
Die neue USB-Funktion ist für Linux gedacht.

## Technische Quellen

* RaceHubOS-Quellarchiv, docs/CU-CARRERA-PROTOCOL.md und vorhandene services/protocol.js
* carreralib: https://github.com/tkem/carreralib (SerialConnection; UART-Telegrammrahmen)
* https://www.redlichelectronics.de/pc-unit.html (elektrische Parameter der PC-UNIT)
