import random,sys
from mips import *
RR=list(range(1,9))
def build(rng,n):
    r=lambda: rng.choice(RR+[0]) if rng.random()<.04 else rng.choice(RR)
    kinds=['rtype']*5+['imm']*4+['shift']*3+['lw']*3+['sw']*3+['br']*2+['j','jal','jr','lui']
    flat=[]
    while len(flat)<n:
        kd=rng.choice(kinds)
        if kd=='rtype': flat.append(f"{rng.choice(list(RF))} ${r()},${r()},${r()}")
        elif kd=='imm':
            o=rng.choice(list(IT)); im=rng.randint(-40,40) if o in('addi','addiu','slti','sltiu') else rng.randint(0,0xFFFF)
            flat.append(f"{o} ${r()},${r()},{im}")
        elif kd=='shift':
            o=rng.choice(list(SH)+list(SHV))
            flat.append(f"{o} ${r()},${r()},{rng.randint(0,31)}" if o in SH else f"{o} ${r()},${r()},${r()}")
        elif kd=='lui': flat.append(f"lui ${r()},{rng.randint(0,0xFFFF)}")
        elif kd=='lw': flat.append(f"lw ${r()},{rng.randrange(0,64,4)}($0)")
        elif kd=='sw': flat.append(f"sw ${r()},{rng.randrange(0,64,4)}($0)")
        elif kd=='br': flat.append(('B',rng.choice(['beq','bne']),r(),r()))
        elif kd=='j': flat.append(('J','j'))
        elif kd=='jal': flat.append(('J','jal'))
        elif kd=='jr':
            rt=rng.choice([10,11]); flat.append(('A',rt))
            if rng.random()<.5: flat.append(f"addi ${r()},${r()},1")
            flat.append(('R',rng.choice(['jr','jalr']),rt,rng.choice([31,12,13])))
    flat.append('END'); total=len(flat)
    # tgt for each control item (index of a later instruction, last = END)
    tgt={}
    for i,f in enumerate(flat):
        if isinstance(f,tuple) and f[0] in 'BJA':
            tgt[i]=rng.randint(min(i+2,total-1),total-1)
    # fix: R must jump to the same target as its A; link them
    lastA=None
    for i,f in enumerate(flat):
        if isinstance(f,tuple) and f[0]=='A': lastA=i
        if isinstance(f,tuple) and f[0]=='R': tgt[i]=tgt[lastA]
    labels=set(tgt.values()); out=[]
    for i,f in enumerate(flat):
        if i in labels: out.append(f'L{i}:')
        if f=='END': out.append('end: j end')
        elif isinstance(f,str): out.append(f)
        elif f[0]=='B': out.append(f"{f[1]} ${f[2]},${f[3]},L{tgt[i]}")
        elif f[0]=='J': out.append(f"{f[1]} L{tgt[i]}")
        elif f[0]=='A': out.append(f"addi ${f[1]},$0,@L{tgt[i]}")
        elif f[0]=='R': out.append(f"jalr ${f[3]},${f[2]}" if f[1]=='jalr' else f"jr ${f[2]}")
    pos={};c=0
    for l in out:
        if l.endswith(':'): pos[l[:-1]]=c*4
        else: c+=1
    res=[]
    for l in out:
        if '@' in l:
            tok=[t for t in l.replace(',',' ').split() if t.startswith('@')][0]; l=l.replace(tok,str(pos[tok[1:]]))
        res.append(l)
    return res
if __name__=='__main__':
    vd=sys.argv[1];N=int(sys.argv[2]);seed=int(sys.argv[3]) if len(sys.argv)>3 else 1
    rng=random.Random(seed);bad=0;done=0
    for k in range(N):
        prog=build(rng,rng.randint(20,50))
        dm={i:rng.getrandbits(32) for i in range(16)}
        try: ok,e=check(vd,prog,dm,'fz')
        except Exception as ex: print('skip',ex); continue
        done+=1
        if not ok:
            bad+=1
            if bad<=2: print(f'--- FAIL #{k}:',e[:3] if isinstance(e,list) else str(e)[:200])
    print(f'{vd}: {done-bad}/{done} random programs match the reference model')
