# Quellen des SDK fuer den direkten Treiber anpassen (im Bauverzeichnis).
import os, re
def lese(n): return open(n, newline='', encoding='latin-1').read()
def schreibe(n, s): open(n, 'w', newline='', encoding='latin-1').write(s)
def ers(s, alt, neu, n=1):
    assert s.count(alt) >= n, (alt, s.count(alt))
    return s.replace(alt, neu) if n == 0 else s.replace(alt, neu, n)
N = '\r\n'
farbe = os.environ.get('FARBE')

s = lese('dmvregs.a86')
s = ers(s, 'direkt\t\tequ\tfalse', 'direkt\t\tequ\ttrue')
if farbe:
    s = re.sub(r'num_planes\tequ\t1\t', 'num_planes\tequ\t3\t', s)
    s = re.sub(r'num_colors\tequ\t2\t', 'num_colors\tequ\t8\t', s)
    s = re.sub(r'next_plane\tequ\t0h\t', 'next_plane\tequ\t324\t', s)
schreibe('dmvregs.a86', s)

if farbe:
    z = lese('dmv_zyxg.a86')
    z = z.replace("'NCR DMV Mono'", "'NCR DMV Farbe'").replace("'NCR Decision Mate V mono 640x400'", "'NCR Decision Mate V Farbe 640x400'")
    schreibe('dmv_zyxg.a86', z)

s = lese('monmmre1.a86')
s = ers(s, N + 'BOX_FILL:' + N, N + 'BOX_FILL0:' + N)
s = s.replace('\tjmps\tBOX_FILL' + N, '\tjmp\tBOX_FILL' + N)
schreibe('monmmre1.a86', s)

s = lese('monmmre2.a86')
s = ers(s, N + 'ABLINE:\tpush\tbp', N + 'ABLINE0:\tpush\tbp')
s = ers(s, N + 'MOV_CUR:' + N, N + 'MOV_CUR:' + N +
        '\tcmp\tim_isr_cs,0\t\t;DMV direkt: aus dem Interrupt nur merken' + N +
        '\tjz\tmc_jetzt' + N + '\tmov\tdz_x,bx' + N + '\tmov\tdz_y,cx' + N +
        '\tmov\tdz_neu,1' + N + '\tretf' + N + 'mc_jetzt:' + N)
schreibe('monmmre2.a86', s)

s = lese('rastop.a86')
s = ers(s, 'public\tCOPY_RFM' + N, 'public\tCOPY_RFM0' + N)
s = ers(s, N + 'COPY_RFM:' + N, N + 'COPY_RFM0:' + N)
s = ers(s, '\tcall\ttouch' + N, '\t;DMV direkt: kein touch, siehe COPY_RFM in direkt.part' + N)
schreibe('rastop.a86', s)

hook1 = ('\t\tpush\tbx' + N + '\t\tpush\tcx' + N + '\t\tpush\tdx' + N +
         '\t\tmov\tax, bx' + N + '\t\tmov\tbx, DESTY' + N + '\t\tmov\tcx, XMX_CLIP' + N +
         '\t\tmov\tdx, DESTY' + N + '\t\tadd\tdx, tempdely' + N + '\t\tcall\ttxt_band' + N +
         '\t\tpop\tdx' + N + '\t\tpop\tcx' + N + '\t\tpop\tbx' + N +
         '\t\tmov\tax, graph_plane' + N)
# Sonderweg (spec_clip_done): Band ab y_position statt DESTY (DESTY ist
# dort die ungeclippte Zelle), bei SPECIAL & SCALE doppelte Hoehe (Stufe 3t)
hook2 = N.join(['\t\tpush\tbx', '\t\tpush\tcx', '\t\tpush\tdx',
    '\t\tmov\tax, XMN_CLIP', '\t\tmov\tbx, y_position', '\t\tmov\tcx, XMX_CLIP',
    '\t\tmov\tdx, tempdely', '\t\ttest\tSPECIAL, SCALE', '\t\tjz\ttxb_h2',
    '\t\tshl\tdx, 1', 'txb_h2:\tadd\tdx, y_position', '\t\tcall\ttxt_band',
    '\t\tpop\tdx', '\t\tpop\tcx', '\t\tpop\tbx',
    '\t\tmov\tax, graph_plane']) + N
# Normaler Text: rechter Rand geschaetzt aus Zeichenzahl und groesster
# Zellbreite (+ Verdickung, Schraege, Rand), hoechstens XMX_CLIP
hook1 = N.join(['\t\tpush\tbx', '\t\tpush\tcx', '\t\tpush\tdx',
    '\t\tmov\tax, T_SCLSTS', '\t\tor\tax, JUST_DEL_WORD', '\t\tor\tax, JUST_DEL_CHAR',
    '\t\tor\tax, JUST_DEL_WORD_REM', '\t\tor\tax, JUST_DEL_CHAR_REM', '\t\tjnz\ttxb_voll',
    '\t\tmov\tax, fi_mx_ce', '\t\tadd\tax, fi_thick',
    '\t\tmul\tword ptr CONTRL+6', '\t\tadd\tax, fi_skew',
    '\t\tadd\tax, fi_r_off', '\t\tadd\tax, 16',
    '\t\tadd\tax, bx', '\t\tjc\ttxb_voll',
    '\t\tcmp\tax, XMX_CLIP', '\t\tjle\ttxb_ok',
    'txb_voll:\tmov\tax, XMX_CLIP', 'txb_ok:\tmov\tcx, ax',
    '\t\tmov\tax, bx', '\t\tmov\tbx, DESTY', '\t\tmov\tdx, DESTY',
    '\t\tadd\tdx, tempdely', '\t\tcall\ttxt_band',
    '\t\tpop\tdx', '\t\tpop\tcx', '\t\tpop\tbx',
    '\t\tmov\tax, graph_plane']) + N
s = lese('opttxt1.a86')
i = s.index('text_no_lxclip:')
j = s.index('\t\tmov\tax, graph_plane' + N, i)
s = s[:j] + hook1 + s[j + len('\t\tmov\tax, graph_plane' + N):]
i = s.index('spec_clip_done:')
j = s.index('\t\tmov\tax, graph_plane' + N, i)
s = s[:j] + hook2 + s[j + len('\t\tmov\tax, graph_plane' + N):]
s = ers(s, '\t\textrn\ttempdely', '\t\textrn\ttempdely', 0) if False else s
s = s.replace('cseg' + N, 'cseg' + N + '\t\textrn\ttxt_band:near' + N, 1)
schreibe('opttxt1.a86', s)

s = lese('jmptbl.a86')			# v_gtext ueber d_gtext_dmv (Stufe 3t)
s = ers(s, 'd_gtext:near', 'd_gtext:near,d_gtext_dmv:near')
s = ers(s, '\t\tdw offset d_gtext' + N, '\t\tdw offset d_gtext_dmv' + N)
schreibe('jmptbl.a86', s)

s = lese('dmvmdvsp.a86')
k = s.index('if ( num_planes gt 1 )' + N + N + 'clearmem:' + N)
k2 = k + len('if ( num_planes gt 1 )' + N + N + 'clearmem:' + N)
s = s[:k2] + 'if direkt' + N + '\tjmp\tdclear' + N + 'endif' + N + s[k2:]
i = s.index('if( num_planes eq 1 )')
j = s.index('clearmem:' + N, i)
s = s[:j] + 'clearmem:' + N + 'if direkt' + N + '\tjmp\tdclear' + N + 'endif' + N + s[j + len('clearmem:' + N):]
schreibe('dmvmdvsp.a86', s)
print('direkt_patch ok')
