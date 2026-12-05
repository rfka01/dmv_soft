#!/usr/bin/env python3
"""maxalloc.py EXE [ZUSATZ] - setzt maxalloc = minalloc + ZUSATZ Paragraphen
(Vorgabe 128 = 2 KB Near-Heap). Pacific C (Small) setzt maxalloc so, dass
DGROUP volle 64 KB bekommt; der Desktop braucht davon nur einen Bruchteil."""
import sys, struct
p = sys.argv[1]; z = int(sys.argv[2]) if len(sys.argv) > 2 else 128
b = bytearray(open(p, 'rb').read())
assert b[:2] == b'MZ'
mi, ma = struct.unpack_from('<HH', b, 10)
struct.pack_into('<H', b, 12, mi + z)
open(p, 'wb').write(b)
print('%s: minalloc %04Xh, maxalloc %04Xh -> %04Xh' % (p, mi, ma, mi + z))
