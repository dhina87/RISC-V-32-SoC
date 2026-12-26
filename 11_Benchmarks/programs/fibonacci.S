.option norvc
.text
.globl _start
_start:
    addi x2,x0,1
    addi x4,x0,40
loop:
    add x3,x1,x2
    addi x1,x2,0
    addi x2,x3,0
    addi x4,x4,-1
    bne x4,x0,loop
    ebreak
