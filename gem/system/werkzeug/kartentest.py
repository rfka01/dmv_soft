#!/usr/bin/env python3
"""kartentest.py MAP... - bricht ab, wenn die HLINK-Karte Symbole ohne
Adresse enthaelt. HLINK setzt fuer fehlende Funktionen still 0 ein (so fehlte
prop_anim hinter einem Strg-Z am alten Dateiende, DMV-GEM.md Abschnitt 30)."""
import sys, re
fehler = 0
for p in sys.argv[1:]:
    t = open(p, 'rb').read().decode('latin-1')
    teil = t.split('Symbol Table', 1)
    if len(teil) < 2:
        print('%s: keine Symboltabelle' % p); fehler += 1; continue
    rest = re.sub(r'(\S+)\s+(\S+)\s+([0-9A-F]{5})\b', ' ', teil[1])
    for w in rest.split():
        print('%s: Symbol ohne Adresse: %s' % (p, w)); fehler += 1
sys.exit(1 if fehler else 0)
