.option norvc
.text
.globl _start
_start:
    addi x20,x0,64
loop:
    addi x1,x1,1
    addi x1,x1,1
    addi x1,x1,1
    addi x1,x1,1
    addi x1,x1,1
    addi x1,x1,1
    addi x1,x1,1
    addi x1,x1,1
    addi x20,x20,-1
    bne x20,x0,loop
    ebreak
