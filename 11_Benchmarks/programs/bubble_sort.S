.option norvc
.text
.globl _start
_start:
    addi x1,x0,60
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
    bne x1,x0,outer
    ebreak
