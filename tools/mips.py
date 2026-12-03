import re, subprocess, os, random, shutil, sys
M32=0xFFFFFFFF
RF={'add':0x20,'addu':0x21,'sub':0x22,'subu':0x23,'and':0x24,'or':0x25,'xor':0x26,'nor':0x27,'slt':0x2a,'sltu':0x2b}
SH={'sll':0,'srl':2,'sra':3}; SHV={'sllv':4,'srlv':6,'srav':7}
IT={'addi':8,'addiu':9,'andi':12,'ori':13,'xori':14,'slti':10,'sltiu':11}
def reg(x): return int(x.strip().lstrip('$'))
def assemble(lines):
    labels={};ins=[];pc=0
    for l in lines:
        l=l.split('#')[0].strip()
        if not l: continue
        m=re.match(r'(\w+):\s*(.*)',l)
        if m: labels[m.group(1)]=pc; l=m.group(2)
        if l: ins.append(l); pc+=4
    words=[];prog=[]
    for idx,l in enumerate(ins):
        op,_,rest=l.partition(' ');a=[x.strip() for x in rest.split(',')] if rest else []
        pc=idx*4
        def tgt(t): return labels[t] if t in labels else int(t,0)
        if op=='nop': w=0;d=('nop',)
        elif op in RF: d=(op,reg(a[0]),reg(a[1]),reg(a[2])); w=(reg(a[1])<<21)|(reg(a[2])<<16)|(reg(a[0])<<11)|RF[op]
        elif op in SH: d=(op,reg(a[0]),reg(a[1]),int(a[2],0)); w=(reg(a[1])<<16)|(reg(a[0])<<11)|(int(a[2],0)<<6)|SH[op]
        elif op in SHV: d=(op,reg(a[0]),reg(a[1]),reg(a[2])); w=(reg(a[2])<<21)|(reg(a[1])<<16)|(reg(a[0])<<11)|SHV[op]  # op rd, rt, rs
        elif op=='jr': d=(op,reg(a[0])); w=(reg(a[0])<<21)|8
        elif op=='jalr': d=(op,reg(a[0]),reg(a[1])); w=(reg(a[1])<<21)|(reg(a[0])<<11)|9  # jalr rd, rs
        elif op in IT: im=int(a[2],0); d=(op,reg(a[0]),reg(a[1]),im); w=(IT[op]<<26)|(reg(a[1])<<21)|(reg(a[0])<<16)|(im&0xFFFF)
        elif op=='lui': im=int(a[1],0); d=(op,reg(a[0]),im); w=(15<<26)|(reg(a[0])<<16)|(im&0xFFFF)
        elif op in('lw','sw'):
            m=re.match(r'(-?\w+)\((\$\d+)\)',a[1]); off=int(m.group(1),0); b=reg(m.group(2))
            d=(op,reg(a[0]),off,b); w=((35 if op=='lw' else 43)<<26)|(b<<21)|(reg(a[0])<<16)|(off&0xFFFF)
        elif op in('beq','bne'):
            off=(tgt(a[2])-(pc+4))//4; d=(op,reg(a[0]),reg(a[1]),off); w=((4 if op=='beq' else 5)<<26)|(reg(a[0])<<21)|(reg(a[1])<<16)|(off&0xFFFF)
        elif op in('j','jal'):
            t=tgt(a[0]); d=(op,t); w=((2 if op=='j' else 3)<<26)|((t>>2)&0x3FFFFFF)
        else: raise Exception('bad '+l)
        words.append(w&M32);prog.append(d)
    return words,prog
def s32(x): x&=M32; return x-(1<<32) if x>>31 else x
def simulate(prog,dmem,maxsteps=20000):
    R=[0]*32;pc=0;mem=dict(dmem);steps=0
    while steps<maxsteps:
        steps+=1
        i=pc//4
        d=prog[i] if i<len(prog) else ('nop',)
        op=d[0];npc=pc+4
        def wr(r,v):
            if r: R[r]=v&M32
        if op=='nop':pass
        elif op in RF:
            _,rd,rs,rt=d;a,b=R[rs],R[rt]
            v={'add':a+b,'addu':a+b,'sub':a-b,'subu':a-b,'and':a&b,'or':a|b,'xor':a^b,'nor':~(a|b),
               'slt':int(s32(a)<s32(b)),'sltu':int(a<b)}[op];wr(rd,v)
        elif op in SH:
            _,rd,rt,sh=d;v={'sll':R[rt]<<sh,'srl':R[rt]>>sh,'sra':s32(R[rt])>>sh}[op];wr(rd,v)
        elif op in SHV:
            _,rd,rt,rs=d;sh=R[rs]&31;v={'sllv':R[rt]<<sh,'srlv':R[rt]>>sh,'srav':s32(R[rt])>>sh}[op];wr(rd,v)
        elif op=='jr': npc=R[d[1]]
        elif op=='jalr': t=R[d[2]];wr(d[1],pc+4);npc=t
        elif op in IT:
            _,rt,rs,im=d;a=R[rs];se=im&M32 if im>=0 else (im&M32);ze=im&0xFFFF
            v={'addi':a+se,'addiu':a+se,'andi':a&ze,'ori':a|ze,'xori':a^ze,'slti':int(s32(a)<s32(se)),'sltiu':int(a<se)}[op];wr(rt,v)
        elif op=='lui': wr(d[1],(d[2]&0xFFFF)<<16)
        elif op=='lw': wr(d[1],mem.get(((R[d[3]]+d[2])&M32)>>2,0))
        elif op=='sw': mem[((R[d[3]]+d[2])&M32)>>2]=R[d[1]]
        elif op in('beq','bne'):
            _,rs,rt,off=d;t=(R[rs]==R[rt]) if op=='beq' else (R[rs]!=R[rt])
            if t:npc=pc+4+off*4
        elif op=='j':npc=d[1]
        elif op=='jal':wr(31,pc+4);npc=d[1]
        if npc==pc: break          # self-loop = halt
        pc=npc
    else: raise Exception('no halt')
    return R,mem
def run_rtl(vdir,words,dmem,ncycles,tag='t'):
    wd=f'/tmp/run_{tag}';shutil.rmtree(wd,ignore_errors=True);os.makedirs(wd)
    open(f'{wd}/program.mem','w').write('\n'.join(f'{w:08x}' for w in words)+'\n')
    mx=max(dmem)+1 if dmem else 1
    open(f'{wd}/data50.mem','w').write('\n'.join(f'{dmem.get(i,0):08x}' for i in range(mx))+'\n')
    srcs=[f for f in os.listdir(vdir) if f.endswith('.v') and f!='TopPipeline_tb.v']
    cmd=['iverilog','-g2005','-DNCYCLES=%d'%ncycles,'-o',f'{wd}/sim','/agent/repos/CAD_project3_RadinDrake/tools/tb_dump.v']+[f'{vdir}/{f}' for f in srcs]
    r=subprocess.run(cmd,capture_output=True,text=True)
    if r.returncode: return None,None,r.stderr
    o=subprocess.run(['vvp',f'{wd}/sim'],cwd=wd,capture_output=True,text=True,timeout=120).stdout
    R=[0]*32;mem={}
    for l in o.splitlines():
        p=l.split()
        if len(p)==3 and p[0]=='REG': R[int(p[1])]=int(p[2],16) if 'x' not in p[2] else -1
        if len(p)==3 and p[0]=='MEM':
            v=int(p[2],16) if 'x' not in p[2] else -1
            if v: mem[int(p[1])]=v
    return R,mem,o
def check(vdir,lines,dmem=None,name='test',verbose=True):
    dmem=dmem or {}
    words,prog=assemble(lines)
    R,mem=simulate(prog,dmem)
    n=len(prog)
    # generous cycle count
    r,m,o=run_rtl(vdir,words,dmem,n*6+200,name)
    if r is None: return False,o
    errs=[]
    for i in range(32):
        if r[i]!=R[i]: errs.append(f'${i}: expected {R[i]:08x} got {r[i]&M32:08x}')
    em={k:v for k,v in mem.items() if v}
    for k in sorted(set(em)|set(m)):
        if em.get(k,0)!=m.get(k,0): errs.append(f'mem[{k}]: expected {em.get(k,0):08x} got {m.get(k,0)&M32:08x}')
    return (not errs),errs
