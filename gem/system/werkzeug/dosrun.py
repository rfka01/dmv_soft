#!/usr/bin/env python3
"""dosrun.py VERZ BEFEHL... - Befehle in DOSBox ohne Bildschirm ausfuehren.
C: = VERZ; Pacific C muss dort unter C:\\PACIFIC liegen. Die Ausgabe jedes
Befehls landet in C:\\LOG.TXT und wird danach ausgegeben. Pacific C 7.51
(CPP, P1, HLINK) sind 386-Programme mit Extender, darum DOSBox statt emu2."""
import sys, subprocess, os
verz = os.path.abspath(sys.argv[1])
conf = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dosbox.conf')
z = ['@echo off', 'set PATH=C:\\PACIFIC\\BIN', 'set TEMP=C:\\TMP', 'del C:\\LOG.TXT']
for c in sys.argv[2:]:
    z.append(c if c.lower().startswith('cd ') else c + ' >> C:\\LOG.TXT')
z.append('exit')
os.makedirs(os.path.join(verz, 'TMP'), exist_ok=True)
open(os.path.join(verz, '_START.BAT'), 'w', newline='').write('\r\n'.join(z) + '\r\n')
env = dict(os.environ, SDL_VIDEODRIVER='dummy', SDL_AUDIODRIVER='dummy')
subprocess.run(['timeout', '1800', 'dosbox', '-conf', conf, '-c', 'mount c "%s"' % verz,
                '-c', 'c:', '-c', '_START.BAT'],
               env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
print(open(os.path.join(verz, 'LOG.TXT'), 'rb').read().decode('cp437', 'replace').replace('\r', ''))
