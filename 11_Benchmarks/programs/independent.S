.option norvc
.text
.globl _start
_start:
    addi x20,x0,64
loop:
    addi x1,x1,1
    addi x2,x2,1
    addi x3,x3,1
    addi x4,x4,1
    addi x5,x5,1
    addi x6,x6,1
    addi x7,x7,1
    addi x8,x8,1
    addi x20,x20,-1
    bne x20,x0,loop
    ebreak
