# DMVCMD – Dateimanager für die NCR DMV

Zweispaltiger Dateimanager im Stil des Norton Commander, aber für die DMV:
Er rendert **ausschließlich über DOS (INT 21h) und ANSI-Escapes**, weil die
DMV keinen CPU-adressierbaren Bildspeicher hat. Klassische NC-Klone (NC 2.01,
Volkov, DOS Navigator, NonameCommander) schreiben direkt in den Bildspeicher
0xB800/0xB000 und laufen darum auf der DMV **nicht**.

(Früherer Name: DMVNC.)

## Dateien

- `dmvcmd.asm` – Quelltext (8086, NASM-Syntax)
- `cpu8086.inc` – erzwingt den 8086-Befehlssatz beim Übersetzen
- `build.sh` – NASM-Build (nur 8086) + versionierte Datendiskette schreiben
- `test.sh` – Abbild kopflos im DMV-MAME prüfen (A: DOS, B: Daten)
- `mkdata360.py` – leere 360-KB-Datendiskette (FAT12, ohne DOS) erzeugen
- `mkimage.py` – Dateien mit echtem Build-Datum in ein FAT12-Abbild einfügen/ersetzen
- `fat12.py` / `fat12write.py` – FAT12 lesen / eine Datei ersetzen
- `DC.BAT` – ruft auf dem Abbild `DMVCMD` auf

Von `build.sh` erzeugt (nicht im Repo): `dmvcmd.com`, die Versions-Textdatei
`DMVCMD.V11` und – zur Laufzeit auf der Datendiskette – `DMVCMD.INI` (merkt
sich den zuletzt gewählten Bedienmodus).

## Datenträger

Das gebaute Abbild (`../images/dmvcmd_v11.img`) ist eine **reine Datendiskette
ohne DOS**. Format: 360 KB, FAT12, Datensatzkennung (media descriptor)
**0xFD**, BPB nach dem DOS-3.3-Port (dmv_os, `build_img.py`): bps=512, spc=2,
nroot=112, tot=720, spf=2, spt=9, heads=2, cyls=40. Der Bootsektor ist
IBM-kompatibel (55AA-Signatur, Hinweis „Keine Systemdiskette"), die DMV
selbst bootet jedoch über ihre Firmware.

Zum Benutzen von einer DOS-Startdiskette booten, die Datendiskette als
zweites Laufwerk (B:) einlegen, dann `B:` und `DC` eingeben.

## Sprache

Alle Programmtexte sind deutsch. Umlaute werden in den knappen Menü- und
Statuszeilen vermieden (ASCII), damit sie auf jeder DMV-Konsole und in MAME
unabhängig vom Zeichensatz richtig erscheinen.

## Bedienung

Zwei Modi, umschaltbar mit `o`. Der zuletzt gewählte Modus wird in
`DMVCMD.INI` auf der Datendiskette gemerkt und beim nächsten Start geladen
(Vorgabe beim ersten Start: Buchstabenmodus).

**Buchstabenmodus** (DOS-2.1-tauglich): `j`/`k` bewegen, `TAB` wechselt die
Seite, `ENTER` öffnet ein Verzeichnis, `c` kopiert, `d` wählt das Laufwerk,
`m` schaltet Farbe/Mono, `t` springt nach oben, `q` beendet.

**Funktionstastenmodus** (näher am Norton-Commander-Original): `F3` Ansicht,
`F5` Kopie, `F7` Verzeichnis anlegen, `F8` Löschen, `TAB` Seite, `F10` Ende.
Die Buchstabenkürzel bleiben hier zusätzlich erreichbar, damit auf einer
reinen DOS-2.11-Konsole nichts fehlt.

In **beiden** Modi gehen auch die Pfeiltasten (hoch/runter bewegen, links/
rechts wechseln die Seite), `Pos1` springt an den Anfang, und der
ADM-3A-/WordStar-Diamant (`^E`/`^X`/`^S`/`^D`).

`F3`/`F7`/`F8` sind vorerst nur Platzhalter („Funktion noch nicht
verfügbar"); die Logik (Ansicht, Verzeichnis anlegen, Löschen) folgt in
eigenen Schritten.

### Tastatur-Hintergrund

DMVCMD liest Tasten über `INT 21h AH=07h` (Einzelzeichen ohne Echo). Die
DMV-Konsole liefert Sondertasten hardwareseitig als **einzelne** Codes
(kein `00h`-Präfix wie beim PC), bestätigt aus `dmv_os` (`dmvcon.inc`,
`DMV-Hardware-Boot-und-Bildschirm.md` Abschnitt 4):

| Taste | Code | Taste | Code |
|---|---|---|---|
| Pos1 | 81h | Cursor hoch | 84h |
| Cursor links | 82h | Cursor rechts | 85h |
| Cursor runter | 83h | F1…F20 | E0h…F3h |

Das gilt unter DOS 2.11 wie 3.3, weil es NCRs `KBDTBL` auf Firmware-Ebene
ist. Die Pfeil- und F-Tasten-Erkennung ist in MAME nicht über die
Zeichen-Eingabe prüfbar (die DMV-Tastatur ist ein echtes 8741-Modell, kein
Zeichen-Mapping) – dieser Punkt ist auf echter Hardware zu bestätigen.

**DMVKEY:** DMVCMD läuft an einem residenten DMVKEY (hängt in `INT 21h`
Funktion 0Ah, dem Zeileneditor) vorbei, weil es die Tasten selbst über
Funktion 07h liest. DMVKEYs Befehlsgeschichte und Shift-Fn-Belegung bleiben
dabei unberührt; eine Sicherung ist nicht nötig.

Die Einträge sind sortiert: zuerst `..`, dann Verzeichnisse, dann Dateien,
jeweils alphabetisch.
