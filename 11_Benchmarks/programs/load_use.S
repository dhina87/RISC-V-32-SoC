.option norvc
.text
.globl _start
_start:
    addi x4,x0,256
loop:
    lw x2,0(x1)
    add x3,x3,x2
    addi x1,x1,4
    bne x1,x4,loop
    ebreak
