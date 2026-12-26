"""Regenerate the seven self-contained RV32I microbenchmarks. Python 3, no dependencies."""
from pathlib import Path
out = Path(__file__).resolve().parent / 'programs'
def emit(name, body):
    # The small encoder supports only the instructions used below.
    labels, code = {}, []
    body = body.strip()+'\n    ebreak\n'
    for line in body.splitlines():
        s = line.strip()
        if s.endswith(':'): labels[s[:-1]] = len(code)*4
        elif s: code.append(s)
    assert len(code)<=64
    def reg(s): return int(s[1:])
    def encode(pc, line):
        op,*args = line.replace(',',' ').replace('(',' ').replace(')',' ').split()
        if op=='ebreak': return 0x100073
        a,b,c=args
        if op=='addi': return (int(c)&4095)<<20 | reg(b)<<15 | reg(a)<<7 | 19
        if op=='add': return reg(c)<<20 | reg(b)<<15 | reg(a)<<7 | 51
        if op=='lw': return int(b)<<20 | reg(c)<<15 | 2<<12 | reg(a)<<7 | 3
        if op=='sw':
            v=int(b)
            return (v>>5)<<25 | reg(a)<<20 | reg(c)<<15 | 2<<12 | (v&31)<<7 | 35
        v=labels[c]-pc
        f={'bne':1,'blt':4,'bge':5}[op]
        return ((v>>12)&1)<<31 | ((v>>5)&63)<<25 | reg(b)<<20 | reg(a)<<15 | f<<12 | ((v>>1)&15)<<8 | ((v>>11)&1)<<7 | 99
    words=[encode(i*4,line) for i,line in enumerate(code)]
    (out/(name+'.S')).write_text('.option norvc\n.text\n.globl _start\n_start:\n    '+body)
    (out/(name+'.hex')).write_text(''.join('%08x\n'%w for w in words+[19]*(64-len(words))))
for name,dep in [('independent',False),('dependent',True)]:
    ops=['    addi x%d,x%d,1'%(1 if dep else i+1,1 if dep else i+1) for i in range(8)]
    emit(name,'    addi x20,x0,64\nloop:\n'+'\n'.join(ops)+'''
    addi x20,x20,-1
    bne x20,x0,loop''')
for name,schedule in [('load_use',False),('scheduled',True)]:
    ops=['    add x3,x3,x2','    addi x1,x1,4']
    if schedule: ops.reverse()
    emit(name,'''    addi x4,x0,256
loop:
    lw x2,0(x1)
'''+ '\n'.join(ops)+'''
    bne x1,x4,loop''')
emit('branch', '''    addi x1,x0,128
loop:
    addi x1,x1,-1
    bne x1,x0,loop''')
emit('fibonacci','''    addi x2,x0,1
    addi x4,x0,40
loop:
    add x3,x1,x2
    addi x1,x2,0
    addi x2,x3,0
    addi x4,x4,-1
    bne x4,x0,loop''')
emit('bubble_sort','''    addi x1,x0,60
outer:
    addi x2,x0,0
inner:
    lw x3,0(x2)
    lw x4,4(x2)
    bge x4,x3,ordered
    sw x4,0(x2)
    sw x3,4(x2)
ordered:
    addi x2,x2,4
    blt x2,x1,inner
    addi x1,x1,-4
    bne x1,x0,outer''')
