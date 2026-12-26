# Demo encoder for the supported instructions only.
from pathlib import Path
out = Path(__file__).resolve().parent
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
        if op=='andi': return (int(c)&4095)<<20 | reg(b)<<15 | 7<<12 | reg(a)<<7 | 19
        if op=='addi': return (int(c)&4095)<<20 | reg(b)<<15 | reg(a)<<7 | 19
        if op=='add': return reg(c)<<20 | reg(b)<<15 | reg(a)<<7 | 51
        if op=='lw': return int(b)<<20 | reg(c)<<15 | 2<<12 | reg(a)<<7 | 3
        if op=='sw':
            v=int(b)
            return (v>>5)<<25 | reg(a)<<20 | reg(c)<<15 | 2<<12 | (v&31)<<7 | 35
        v=labels[c]-pc
        f={'beq':0,'bne':1,'blt':4,'bge':5}[op]
        return ((v>>12)&1)<<31 | ((v>>5)&63)<<25 | reg(b)<<20 | reg(a)<<15 | f<<12 | ((v>>1)&15)<<8 | ((v>>11)&1)<<7 | 99
    words=[encode(i*4,line) for i,line in enumerate(code)]
    (out/(name+'.S')).write_text('.option norvc\n.text\n.globl _start\n_start:\n    '+body)
    (out/(name+'.hex')).write_text(''.join('%08x\n'%w for w in words+[19]*(64-len(words))))
emit('program','''
    addi x1,x0,256
    addi x2,x0,512
    addi x3,x0,768
    addi x4,x0,85
    sw x4,0(x0)
    lw x5,0(x0)
    sw x5,4(x2)
    addi x6,x0,255
    sw x6,8(x2)
    sw x6,20(x2)
    addi x0,x0,0
    addi x0,x0,0
    lw x7,0(x2)
    sw x7,4(x0)
    addi x8,x0,24
    sw x8,4(x3)
    addi x8,x0,1000
    sw x8,8(x3)
    addi x8,x0,5
    sw x8,0(x3)
    addi x9,x0,79
    sw x9,0(x1)
wait_o:
    lw x10,4(x1)
    andi x10,x10,1
    beq x10,x0,wait_o
    lw x11,0(x1)
    sw x11,8(x0)
    addi x9,x0,75
    sw x9,0(x1)
wait_k:
    lw x10,4(x1)
    andi x10,x10,1
    beq x10,x0,wait_k
    lw x11,0(x1)
    sw x11,12(x0)
wait_timer:
    lw x12,16(x3)
    beq x12,x0,wait_timer
    sw x12,16(x3)
    sw x12,16(x0)''')
