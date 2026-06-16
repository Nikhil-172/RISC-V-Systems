.section .data
N: .dword 1

.section .text
.global main

main:
la t1,N
ld a0,0(t1)
li a1,0
call sumDigits
li a7,93
ecall

sumDigits:

li t0,10
blt a0,t0,base

addi sp,sp,-16
sd ra,8(sp)

rem t1,a0,t0
add a1,a1,t1

div a0,a0,t0
call sumDigits

j exit

base:
add a0,a0,a1
ret

exit:
ld ra,8(sp)
addi sp,sp,16
ret

