.option norvc
.text
.globl _start
_start:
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
    sw x12,16(x0)
    ebreak
