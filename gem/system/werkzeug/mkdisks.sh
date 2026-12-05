#!/bin/sh
# mkdisks.sh STUFE - baut den Diskettensatz "DMV OpenGEM v<STUFE>" nach
# ../build: DMV-OpenGEM-v<STUFE>-System.IMG (OPENGEM<STUFE>-1) und
# DMV-OpenGEM-v<STUFE>-Treiber.IMG (OPENGEM<STUFE>-2), je 360 KB ohne DOS.
# Vorher: sh bau.sh alle, ../anwendungen/build.sh. Braucht mtools.
#   CHOICE  CHOICE.COM aus dmv_os (tools/choice), Pflicht
#   DLVGA   Verzeichnis mit DL*.VGA (Decision Line, aus dem ROM des Nutzers),
#           wahlweise
set -e
ST=${1:?Stufe fehlt, z.B. 3z}
H=$(cd "$(dirname "$0")/.." && pwd)
B=$H/build; I=$H/installation; A=$H/../anwendungen/aus; V=$H/../schriften/vga
U=$(echo $ST | tr a-z A-Z)
[ -f "$CHOICE" ] || { echo "CHOICE (CHOICE.COM) fehlt"; exit 1; }
export MTOOLS_NO_VFAT=1 MTOOLS_SKIP_CHECK=1
neu() { rm -f "$1"; mformat -C -f 360 -v "$2" -i "$1" ::; }
D1=$B/DMV-OpenGEM-v$ST-System.IMG
neu $D1 OPENGEM$U-1
mcopy -i $D1 "$CHOICE" ::CHOICE.COM
mcopy -i $D1 $H/desktop/DESKHI.ICN $B/DESKTOP.APP $I/DESKTOP.INF $H/desktop/DESKTOP.RSC \
  $I/FARBE.CFG $I/GEM.BAT $B/GEM.EXE $H/aes/GEM.RSC $I/GEMFARBE.BAT $I/GEMMONO.BAT \
  $I/GEMPREP.BAT $I/GEMPREP2.BAT $I/GEMSCHR.BAT $B/GEMVDI.EXE $I/GEMZUB.BAT \
  $I/LIESMICH.TXT $I/MONO.CFG ::
D2=$B/DMV-OpenGEM-v$ST-Treiber.IMG
neu $D2 OPENGEM$U-2
mcopy -i $D2 $V/AA*.VGA $V/AI*.VGA $V/FH*.VGA ::
[ -n "$DLVGA" ] && mcopy -i $D2 $DLVGA/DL*.VGA ::
mcopy -i $D2 $H/aes/AES-DMV.DIF $H/desktop/DESK-DMV.DIF $H/vdi/VDI-DMV.DIF \
  $B/MONO.DRV $B/FARBE.DRV $I/GEMPREP.BAT $A/UHR.ACC $A/RECHNER.ACC $A/NOTIZ.ACC \
  $A/SCHRIFT.APP ::
mdir -i $D1 :: | tail -2; mdir -i $D2 :: | tail -2
