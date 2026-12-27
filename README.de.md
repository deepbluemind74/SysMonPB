# SysMonPB

*[English](README.md)*

SysMonPB ist ein Systemmonitor für Windows mit 40 Designs, vom schlichten dunklen Fenster bis zur Steampunk-Instrumententafel. Er besteht aus einem einzigen Programm von etwa 4 MB und braucht weder Installation noch Laufzeitumgebung. Geschrieben ist er in **PureBasic**, die Oberfläche stammt von [AsmUI](https://github.com/deepbluemind74/AsmUI).

![SysMonPB im dunklen Design](docs/images/dark.de.jpg)

## Herunterladen

1. Die ZIP-Datei vom [neuesten Release](https://github.com/deepbluemind74/SysMonPB/releases/latest) laden und entpacken.
2. `SysMonPB.exe` starten.

Nötig ist Windows 10 (ab Version 1703) mit 64 Bit. Getestet ist SysMonPB unter Windows 10 (22H2), unter Windows 11 noch nicht.

Das Programm ist nicht digital signiert. Windows zeigt deshalb beim ersten Start eventuell eine Warnung.

## Was es anzeigt

- **CPU:** Gesamtlast, Last und Takt jedes logischen Prozessors, dazu Angaben wie Kerne, Caches und Befehlssätze
- **Speicher:** belegt, frei und zugesichert
- **Netzwerk:** empfangene und gesendete Daten je Sekunde, alle Netzwerkkarten zusammen
- **Laufwerke:** belegter und freier Platz, dazu die Auslastung jedes Laufwerks
- **GPU:** Last jeder Grafikkarte (ab Windows 10 Version 1709)
- **Prozesse:** CPU, Speicher, Threads, Handles sowie gelesene und geschriebene Daten je Sekunde
- **Laufzeit:** Zeit, seit der PC eingeschaltet oder neu gestartet wurde. Mit dem Schnellstart von Windows zeigt der Task-Manager mehr, weil er ab dem letzten Neustart zählt.

Alle Werte werden einmal je Sekunde aktualisiert. Wählt man in der Tabelle einen Prozess, zeigen die Diagramme diesen statt des ganzen Rechners; Laufwerke und GPU gelten immer für den ganzen Rechner.

## Was man damit machen kann

- **Prozesse suchen und sortieren,** ihren Dateipfad öffnen, Name oder PID kopieren
- **Einen Prozess beenden,** zusammen mit allem, was er gestartet hat. SysMonPB fragt vorher nach und weigert sich, wenn Windows ohne einen dieser Prozesse abstürzen würde.
- **Wie der Task-Manager zählen:** ein Schalter im Menü, damit sich die Werte mit denen des Task-Managers vergleichen lassen
- **Zurückblicken** über 1, 5, 15 oder 60 Minuten. Auch eine Spitze von einer Sekunde bleibt sichtbar; zeigt man mit der Maus darauf, steht da, wann sie war.
- **Sich warnen lassen,** wenn die CPU eine Minute lang über 90 % liegt, der Speicher fast voll ist oder ein Laufwerk weniger als 5 % frei hat
- **Messwerte als CSV speichern,** zum Beispiel für Excel: eine Zeile je Sekunde, bis zur letzten Stunde
- **Diagramme kopieren, speichern oder drucken**
- **Zoomen** von 75 bis 300 %, zusätzlich zur Skalierung von Windows
- **Symbol neben der Uhr,** das die CPU-Last als Zahl zeigt. Minimiert man das Fenster, läuft SysMonPB dort weiter.
- **Immer im Vordergrund,** wenn man die Werte beim Arbeiten im Blick behalten will
- **Deutsch und Englisch,** mit einem Tooltip zu jeder Anzeige

## Designs

Zehn Designs sind schlichte Fenster: System (richtet sich nach Windows), Dunkel, Hell, Mitternacht, Terminal, Ozean, Rose, Hoher Kontrast, Papier und Wald. Die übrigen 30 gehören zu neun Gruppen, und jedes davon hat eine eigene Anordnung. Einige Beispiele:

| | |
|---|---|
| ![Steampunk: Hauptinstrument](docs/images/steampunk.de.jpg)<br>Steampunk: Hauptinstrument | ![Spaceship: Hologramm-Cockpit](docs/images/spaceship-hologram.de.jpg)<br>Spaceship: Hologramm-Cockpit |
| ![Spaceship: Flugdisplay](docs/images/spaceship-flight.de.jpg)<br>Spaceship: Flugdisplay | ![Biohazard: Hochsicherheitslabor](docs/images/biohazard.de.jpg)<br>Biohazard: Hochsicherheitslabor |
| ![Submarine: Tauchkapsel](docs/images/submarine.de.jpg)<br>Submarine: Tauchkapsel | ![Cockpit: Bordingenieur](docs/images/cockpit.de.jpg)<br>Cockpit: Bordingenieur |
| ![Audio: Mischpult](docs/images/audio.de.jpg)<br>Audio: Mischpult | ![Blueprint: Datenblatt](docs/images/blueprint.de.jpg)<br>Blueprint: Datenblatt |
| ![Notebook: Abgerissenes Blatt](docs/images/notebook.de.jpg)<br>Notebook: Abgerissenes Blatt | ![Kids: Sonnentag](docs/images/kids.de.jpg)<br>Kids: Sonnentag |

Das Programm ist sparsam. Auf dem Testrechner (20 logische Prozessoren, Fenster mit 1400 × 800 Punkten) brauchte das schlichte Design „Dunkel“ etwa 1 % eines logischen Prozessors und etwa 10 MB RAM (Arbeitssatz). Die gemessenen aufwendigen Designs lagen bei 2 bis 5 % und bis zu 30 MB.

## Bedienung

Das Design wählt man oben in der Liste oder blättert mit den Pfeiltasten links und rechts durch. Alles andere steht im Menü, das sich mit einem Rechtsklick öffnet; die Einträge hängen davon ab, wo man klickt. Beim ersten Start ist das Programm auf einem deutschen Windows deutsch, sonst englisch; ändern lässt sich das unter *Sprache*.

Beim Minimieren verschwindet das Fenster, und das Symbol neben der Uhr bleibt, eventuell hinter dem kleinen Pfeil dort. Es ist grün, ab 80 % CPU-Last gelb und ab 92 % rot. Ein Klick darauf holt das Fenster zurück, ein Rechtsklick öffnet ein kleines Menü. Wer lieber normal minimiert, schaltet im Menü *Symbol neben der Uhr* aus. Schließen beendet das Programm immer.

Wie weit die Diagramme zurückreichen, wählt man im Menü unter *Zeitraum*. SysMonPB behält die letzte Stunde im Arbeitsspeicher; mit F5 oder beim Beenden wird sie gelöscht. Die CSV-Datei benutzt das Dezimal- und das Listentrennzeichen, die in Windows eingestellt sind, damit Excel sie auf demselben Rechner richtig öffnet.

Jede Warnung kommt einmal und erst dann wieder, wenn es dazwischen besser war. Bei CPU und Speicher nennt sie den Prozess, der am meisten braucht. Sie erscheint oben im Fenster und als Benachrichtigung von Windows. Ist das Fenster minimiert, blinkt außerdem das Symbol neben der Uhr; das hilft, wenn Benachrichtigungen in Windows abgeschaltet sind. Unter *Warnungen* im Menü lässt sich jede einzeln ein- und ausschalten. Wer die Grenzwerte ändern will, beendet SysMonPB und bearbeitet den Abschnitt `[Alerts]` in `SysMonPB.ini`.

SysMonPB merkt sich Design, Sprache, Zoom, Zeitraum, Größe und Position des Fensters, Spaltenbreiten, Sortierung und die Schalter im Menü. Alles steht in `SysMonPB.ini` im selben Ordner wie `SysMonPB.exe`; löscht man diese Datei, gelten wieder die Standardwerte. Darf das Programm in seinen Ordner nicht schreiben, zum Beispiel unter `C:\Program Files`, läuft es trotzdem, speichert aber nichts.

| Taste oder Maus | Wirkung |
|---|---|
| F5 | Aktualisieren |
| F11 oder Doppelklick auf eine freie Stelle | Vollbild |
| Pfeil links oder rechts | Voriges oder nächstes Design; nach dem letzten geht es von vorne los |
| Strg+F | Prozess suchen |
| Strg+1 bis Strg+9 | Nach Spalte sortieren |
| Strg+Plus, Strg+Minus, Strg+0 oder Strg+Mausrad | Zoom |
| Esc | Rückfrage oder Suche schließen, sonst beenden |

SysMonPB braucht keine Administratorrechte. Manche Prozesse lässt Windows allerdings nur einen Administrator beenden; dafür gibt es im Menü *Als Administrator neu starten*.

## Selbst übersetzen

Nötig ist **PureBasic 6.50 x64**. Alles andere liegt in diesem Repository.

```powershell
git clone https://github.com/deepbluemind74/SysMonPB.git
cd SysMonPB
powershell -ExecutionPolicy Bypass -File build.ps1
```

Danach liegt das Programm unter `dist\SysMonPB.exe`. Ist PureBasic nicht im üblichen Ordner installiert, hilft `-Compiler "Pfad\zu\pbcompiler.exe"`. Mit `-Zip` entsteht zusätzlich das Archiv für ein Release.

In der PureBasic-IDE öffnet man `src\SysMonPB.pb` und übersetzt es dort. Wer die Optionen selbst einstellt, schaltet **Threadsicheres Executable** und die **DPI-Unterstützung** ein.

| Ordner | Inhalt |
|---|---|
| `src` | Quelltext. `SysMonPB.pb` ist die Hauptdatei, `SysMonPB_Data.pbi` liest die Messwerte (GPU und Aktivität der Laufwerke in `SysMonPB_Devices.pbi`, den letzten Start in `SysMonPB_Uptime.pbi`) und kommt ohne Oberfläche aus, `SysMonPB_Settings.pbi` speichert die Einstellungen, `SysMonPB_Tray.pbi` ist das Symbol neben der Uhr, `SysMonPB_Alerts.pbi` warnt und `SysMonPB_Csv.pbi` schreibt die CSV-Datei. |
| `lib\AsmUI` | Das GUI-Framework AsmUI |
| `assets` | Symbol, Versionsangaben und Schriften |
| `docs` | Bilder für diese Seite |

Jede Gruppe von Designs hat eine eigene Datei, zum Beispiel `SysMonPB_Steam.pbi`. Die Kommentare im Quelltext sind überwiegend auf Deutsch.

## Schriften

Viele Designs nutzen Schriften, die mit Windows oder anderen Programmen kommen. Fehlt eine davon auf dem Rechner, springt eine ähnliche freie Schrift ein, die im Programm steckt. Installiert wird dabei nichts.

## Lizenz

SysMonPB steht unter der [MIT-Lizenz](LICENSE.txt). Einige Bestandteile haben eigene Lizenzen:

- **AsmUI:** [MIT-Lizenz](lib/AsmUI/LICENSE.txt)
- **expat,** der XML-Parser in PureBasic: [MIT-Lizenz](lib/AsmUI/THIRD-PARTY.txt)
- **Schriften:** [SIL Open Font License, GUST Font License und Bitstream-Vera-Lizenz](assets/fonts/LICENSES.txt)
