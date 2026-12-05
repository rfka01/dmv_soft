#!/usr/bin/env python3
# Vergleicht zwei GEM-Treiber (MZ) auf Befehlsebene, Konstanten normiert.
# Aufruf: vergl_drv.py NEU.VGA ALT.DRV [sym]
import sys,struct,subprocess,re,tempfile,os
def code(p):
    b=open(p,'rb').read(); h=struct.unpack('<H',b[8:10])[0]*16
    seg=struct.unpack('<H',b[0x26:0x28])[0]  # Datensegment aus 1. Verschiebung
    return b[h:h+seg*16], seg
d=tempfile.mkdtemp()
out=[]
for i,p in enumerate(sys.argv[1:3]):
    c,seg=code(p); f=os.path.join(d,'%d.bin'%i); open(f,'wb').write(c)
    t=subprocess.run(['ndisasm','-b16',f],capture_output=True,text=True).stdout.splitlines()
    out.append(t); print(p,'Code %04X'%(seg*16))
n=[[re.sub(r'0x[0-9a-f]+','N',re.sub(r'^\S+\s+\S+\s+','',l)) for l in t] for t in out]
for i in 0,1: open(os.path.join(d,'n%d'%i),'w').write('\n'.join(n[i])+'\n')
r=subprocess.run(['diff',os.path.join(d,'n0'),os.path.join(d,'n1')],capture_output=True,text=True).stdout
k=0
for l in r.splitlines():
    m=re.match(r'^(\d+)(?:,(\d+))?([acd])(\d+)(?:,(\d+))?',l)
    if m:
        a1=int(m.group(1));a2=int(m.group(2) or a1);b1=int(m.group(4));b2=int(m.group(5) or b1)
        A=out[0][min(a1,len(out[0]))-1].split()[0]; B=out[1][min(b1,len(out[1]))-1].split()[0]
        print('%-22s neu@%s alt@%s  (%d/%d Zeilen)'%(l,A,B,a2-a1+1 if m.group(3)!='a' else 0,b2-b1+1 if m.group(3)!='d' else 0)); k+=1
print(k,'Abschnitte verschieden')
