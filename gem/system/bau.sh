#!/bin/sh
# Baut GEM fuer die NCR DMV aus den Quellen nach build/ und vergleicht mit
# pruefsummen.txt.
#
#   sh bau.sh [treiber|vdi|aes|desktop|alle]
#
# Werkzeuge (nicht im Repo, alle aus dem OpenGEM-7-RC3-SDK bzw. frei):
#   WERKZEUG  Verzeichnis mit RASM86.EXE und LINK86.EXE (DR, SDK:
#             "VIDEO AND SOUND DRIVERS AND SOURCE CODE/Display (source code)")
#   PACIFIC   ausgepacktes Pacific C 7.51 (SDK: PacificC.exe) mit
#             PPDGEM-S.LIB in lib/ und den GEM-Kopfdateien in include/
#             (SDK: "GEM Developers Kit for Pacific C")
#   EMU2      DOS-Emulator emu2 (github.com/dmsc/emu2), Vorgabe: emu2
#   dosbox    im PATH
set -e
H=$(cd "$(dirname "$0")" && pwd)
B=$H/build
EMU2=${EMU2:-emu2}
WAS=${1:-alle}
mkdir -p $B
fehlt() { echo "$1 fehlt: $2"; exit 1; }
lf2crlf() { python3 -c "import sys; d=open(sys.argv[1],'rb').read().replace(b'\r\n',b'\n').replace(b'\n',b'\r\n'); open(sys.argv[2],'wb').write(d)" "$1" "$2"; }

rasm_werkzeug() {
  [ -f "$WERKZEUG/RASM86.EXE" ] || fehlt WERKZEUG "RASM86.EXE"
  cp "$WERKZEUG/RASM86.EXE" "$1/rasm86.exe"; cp "$WERKZEUG/LINK86.EXE" "$1/link86.exe"
}

treiber() {	# $1 = leer (einfarbig) oder 1 (Farbe)
  Z=$B/treiber${1:+_farbe}; rm -rf $Z; mkdir -p $Z
  for f in $H/treiber/*.a86 $H/treiber/sddmv9.inp; do lf2crlf $f $Z/$(basename $f); done
  lf2crlf $H/treiber/direkt.part $Z/dmvdir.a86
  rasm_werkzeug $Z
  (cd $Z && FARBE=$1 python3 $H/treiber/direkt_patch.py)
  for m in muentry dmv_zyxg jmptbl monobjy monout copttext isin dummy dmv_drv dmpttxt1 dmpttxt2 dmptdraw dmvmblit dmvblit dmvpat enddseg dmvcp dmvfont; do
    (cd $Z && $EMU2 rasm86.exe $m.a86 '$pzsz' > log_$m.txt 2>&1)
    grep -q "errors: *0\." $Z/log_$m.txt || { grep -B1 ERROR $Z/log_$m.txt | head; fehlt "$m" "RASM86-Fehler"; }
  done
  (cd $Z && $EMU2 link86.exe 'sddmv9[i' > log_link.txt 2>&1)
  if [ -n "$1" ]; then cp $Z/sddmv9.vga $B/FARBE.DRV; else cp $Z/sddmv9.vga $B/MONO.DRV; fi
}

vdi() {
  Z=$B/vdi; rm -rf $Z; mkdir -p $Z
  cp $H/vdi/*.A86 $H/vdi/GEMVDI.INP $Z/
  rasm_werkzeug $Z
  for m in entry escape control fonts headers driver utility dosutil data loader command decode stack; do
    (cd $Z && $EMU2 rasm86.exe $m '$szpz' > log_$m.txt 2>&1)
  done
  (cd $Z && $EMU2 link86.exe 'gemvdi[nop]=gemvdi[i]' > log_link.txt 2>&1)
  cp $Z/gemvdi.exe $B/GEMVDI.EXE
}

pacific() {
  [ -d "$PACIFIC/bin" ] || fehlt PACIFIC "Pacific C (bin/, lib/, include/)"
  P=$B/pc; mkdir -p $P
  [ -e $P/PACIFIC ] || ln -s "$(cd "$PACIFIC" && pwd)" $P/PACIFIC
}

aes() {
  pacific
  Z=$B/pc/AES; rm -rf $Z; mkdir -p $Z
  cp $H/aes/*.C $H/aes/*.H $H/aes/*.AS $Z/
  Q="GEMSTART.AS GEMINIT.C GEMGMAIN.AS GEMASYNC.C GEMCTRL.C GEMBASE.C GEMDISP.C GEMFLAG.C GEMINPUT.C GEMPD.C GEMQUEUE.C GEMWRECT.C GEMSUPER.C GEMAPLIB.C GEMEVLIB.C GEMMNLIB.C GEMOBED.C GEMOBLIB.C GEMFMALT.C GEMFMLIB.C GEMSCLIB.C GEMFSLIB.C GEMWMLIB.C GEMSHLIB.C GEMRSLIB.C GEMGRLIB.C GEMGSXIF.C GEMPPLIB.C GEMASM.AS GEMCICON.C XSTATE.C DEBUG.C GEMGRAF.C GSX2.AS OPTIMIZE.C LARGE.AS GEMDOS.C GEMOBJOP.C GEMDOSIF.AS OPTIMOPT.AS GEMGLOBE.AS"
  # CG86 uebersetzt mit -Zg das grosse switch in crysbind falsch (Faelle >= 1000)
  set -- "cd \\AES" "libr x C:\\PACIFIC\\LIB\\86--dsc.lib ldiv.obj lmul.obj"
  OBJ=""
  for q in $Q; do
    case $q in GEMSUPER.C) z="";; *) z="-Zg4";; esac
    set -- "$@" "PACC -c -Bs $z -O $q"; OBJ="$OBJ ${q%.*}.obj"
  done
  set -- "$@" "PACC -c -Bs -O PROEND.AS"
  printf '%s\r\n' "-z -lm -p_TEXT,text,CODE=0/,LDATA=0/,LBSS=0/,NVRAM=0/,data=0/,bss,stack=0/ -oL.OBJ -mAES.MAP" $OBJ LDIV.OBJ LMUL.OBJ PROEND.OBJ > $Z/LINK.LST
  set -- "$@" "hlink @LINK.LST" "objtoexe -e -lDos_hdr L.OBJ GEM.EXE"
  python3 -W ignore $H/werkzeug/dosrun.py $B/pc "$@" | grep -iv "^$" | tail -5
  python3 $H/werkzeug/kartentest.py $Z/AES.MAP
  cp $Z/GEM.EXE $B/GEM.EXE
}

desktop() {
  pacific
  Z=$B/pc/DESK; rm -rf $Z; mkdir -p $Z/SMALL
  cp $H/desktop/*.C $H/desktop/*.H $H/desktop/*.AS $Z/
  O1="desk1 deskact deskfun deskwin"; O2="deskpro deskppd deskobj deskfpd deskins"; O3="deskapp1 deskapp2 deskapp3 deskgraf deskrsrc"; O4="deskosif deskinf deskdir deskgsx main"; O5="desktype deskcds optimize int3 desksupp"
  set -- "cd \\DESK\\SMALL"
  for f in desktop $O1 $O2 $O3 $O5 deskinf deskdir deskgsx main; do
    set -- "$@" "PACC -O$f.obj -Bs -Zg -O -I.. -c ..\\$f.c"
  done
  set -- "$@" "PACC -Odeskosif.obj -Bs -Zg -O -I.. -c ..\\deskosif.as"
  for g in "$O1" "$O2" "$O3" "$O4" "$O5"; do l=""; for f in $g; do l="$l $f.obj"; done; set -- "$@" "libr r tmp.lib$l"; done
  set -- "$@" "PACC -Mtest.map desktop.obj tmp.lib C:\\PACIFIC\\LIB\\PPDGEM-S.LIB"
  python3 -W ignore $H/werkzeug/dosrun.py $B/pc "$@" | grep -iv "^$" | tail -5
  python3 $H/werkzeug/kartentest.py $Z/SMALL/TEST.MAP
  cp $Z/SMALL/DESKTOP.EXE $B/DESKTOP.APP
  python3 $H/werkzeug/maxalloc.py $B/DESKTOP.APP 128
}

case $WAS in
  treiber) treiber; treiber 1;;
  vdi) vdi;;
  aes) aes;;
  desktop) desktop;;
  alle) treiber; treiber 1; vdi; aes; desktop;;
  *) echo "sh bau.sh [treiber|vdi|aes|desktop|alle]"; exit 1;;
esac
cd $B && md5sum -c $H/pruefsummen.txt 2>/dev/null | grep -E ": (OK|FAILED)$" || true
