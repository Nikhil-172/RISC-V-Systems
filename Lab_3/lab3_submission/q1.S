.section .data
N: .dword 6789

.section .text
.global main

main:
la t1,N
ld a0,0(t1)
call sumDigits
li a7,93
ecall

sumDigits:

li t0,10
blt a0,t0,base

addi sp,sp,-16
sd ra,8(sp)

rem t1,a0,t0
sd t1,0(sp)

div a0,a0,t0
call sumDigits

ld t1,0(sp)
add a0,a0,t1
j exit

base:
ret

exit:
ld ra,8(sp)
addi sp,sp,16
ret

