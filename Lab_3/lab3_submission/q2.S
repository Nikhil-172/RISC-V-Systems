.section .data
buffer: .space 21
newline: .byte
.align 3
N: .dword 3

.section .text
.global main

main:

la t0,newline
li t1,'\n'
sb t1,0(t0)

la t0,N
ld a0,0(t0)
ld a1,0(t0)
li a2,0
call print

li a0,0
li a7,93
ecall

print:
addi sp,sp,-32
sd ra,0(sp)
sd a0,8(sp)
sd a1,16(sp)
sd a2,24(sp)

bgt a0,zero,case2
bgt a1,zero,case3

la t0,buffer
add t0,t0,a2
sb zero,0(t0)

li a0,1
la a1,buffer
ld a2,24(sp)
li a7,64
ecall

li a0,1
la a1,newline
li a2,1
li a7,64
ecall
j exit

case2:

li t2,'('
la t0,buffer
add t0,t0,a2
sb t2,0(t0)

addi a0,a0,-1
addi a2,a2,1
call print

ld a0,8(sp)
ld a1,16(sp)
ld a2,24(sp)

case3:

ble a1,a0,exit
li t2,')'
la t0,buffer
add t0,t0,a2
sb t2,0(t0)


addi a1,a1,-1
addi a2,a2,1
call print

exit:
ld ra,0(sp)
addi sp,sp,32
ret



