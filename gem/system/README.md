# GEM für die NCR DMV – System (GPL v2)

Vollständige Quellen des GEM-Systems der Disketten „DMV OpenGEM“:
Bildschirmtreiber, GEMVDI, AES und Desktop. Alles hier stammt aus den von
Caldera 1999 unter der GPL freigegebenen GEM-Quellen von Digital Research
(OpenGEM-7-RC3-SDK, FreeGEM) samt den Änderungen für die DMV und steht
unter der GPL v2 (`LICENSE`). Das ist die benannte Ausnahme von der Regel
„kein fremder Code“ in diesem Repo; Werkzeuge (RASM86, LINK86, Pacific C)
und Original-Binärdateien liegen nicht hier.

| Verzeichnis | Inhalt | Ergebnis |
|---|---|---|
| `treiber/` | Bildschirmtreiber SDDMV9: Rahmen aus dem FreeGEM-SDK (Mono-Code, BBC-Master-Ansatz), DMV-Teile `dmv_drv.a86`, `direkt.part` (Band, GCHRD-Flächen, senkrechte Linien über FIGD, Text in Streifen), `dmvmouse.a86` (K806, serielle Maus an der K801), `dmvmdvsp.a86` (Tastatur über DOS 06h), `dmvupd.a86`; `direkt_patch.py` passt die SDK-Dateien beim Bau an | `MONO.DRV`, `FARBE.DRV` |
| `vdi/` | GEM-3-VDI (GEMVDI), Änderung `VDI-DMV.DIF`: Schriftspeicher bei mehr als 512 KB frei | `GEMVDI.EXE` |
| `aes/` | FreeGEM AES 3.0, Änderungen `AES-DMV.DIF` (u. a. `GEM.AES.Animation`, kein EMS, toter Code entfernt), deutsche `GEM.RSC` | `GEM.EXE` |
| `desktop/` | FreeGEM Desktop 3.2.3, Änderungen `DESK-DMV.DIF` (Fenster-Animation, Speicher unter „Desktop-Info“, Kopieren auf vorhandene Dateien, …), deutsche `DESKTOP.RSC`, `DESKHI.ICN` mit 5,25-Zoll-Diskette | `DESKTOP.APP` |
| `installation/` | `GEMPREP.BAT`/`GEMPREP2.BAT` (fragt mit CHOICE aus dmv_os), `GEM.BAT`, Umschalter, `MONO.CFG`, `FARBE.CFG`, `DESKTOP.INF`, `LIESMICH.TXT` | |
| `werkzeug/` | `dosrun.py` (DOSBox ohne Bildschirm), `kartentest.py`, `maxalloc.py`, `vergl_drv.py` | |

Die Entwicklungsnotizen (Befunde, Messungen, Fallen) stehen im Projekt als
`DMV-GEM.md`.

## Bauen

    WERKZEUG=… PACIFIC=… EMU2=… sh bau.sh [treiber|vdi|aes|desktop|alle]

- `WERKZEUG`: Verzeichnis mit `RASM86.EXE` und `LINK86.EXE` (SDK,
  „VIDEO AND SOUND DRIVERS AND SOURCE CODE/Display (source code)“).
- `PACIFIC`: ausgepacktes Pacific C 7.51 (SDK, `PacificC.exe` ist ein
  Zip), dazu `PPDGEM-S.LIB` nach `lib/` und die Kopfdateien des „GEM
  Developers Kit for Pacific C“ nach `include/`.
- `EMU2`: [emu2](https://github.com/dmsc/emu2) für RASM86/LINK86;
  `dosbox` im Pfad für Pacific C (CPP, P1 und HLINK brauchen einen
  386-Extender).

Ergebnis in `build/`; `bau.sh` vergleicht mit `pruefsummen.txt`. Der Stand
im Repo baut alle fünf Dateien **bytegleich** mit den Disketten
„DMV OpenGEM v3y“.

Fallen beim Bau (Einzelheiten in `DMV-GEM.md`):

- RASM86: Daten-`extrn` nur unter `dseg` erklären; unter `cseg` bekommt
  jeder Zugriff ein CS-Präfix.
- Pacific C: mit `-Zg` übersetzt CG86 das große `switch` in `crysbind`
  falsch, `GEMSUPER.C` daher ohne `-Zg`. Code über 64 KB und fehlende
  Funktionen meldet HLINK nicht; `kartentest.py` prüft die Karte auf
  Symbole ohne Adresse. Text hinter einem Strg-Z liest der Compiler nicht.
- LINK86 liest die INP-Datei in 128-Byte-Blöcken.

In MAME getestet.
