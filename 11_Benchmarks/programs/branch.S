.option norvc
.text
.globl _start
_start:
    addi x1,x0,128
loop:
    addi x1,x1,-1
    bne x1,x0,loop
    ebreak
