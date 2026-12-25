    .option norvc
    .section .text
    .globl _start
_start:
    addi x5,x0,10
    addi x6,x0,20
    add x7,x5,x6
    sw x7,0(x0)
    lw x8,0(x0)
loop:
    jal x0,loop
