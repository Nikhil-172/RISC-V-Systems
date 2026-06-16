.section .data
array: .word 5,2,9,1,3,6
size: .word 6

.section .text
.global main

main:
lw t1,size
addi t1,t1,-1
li t2,0
loop1:
beq t1,t2,end
li t3,0
sub t4,t1,t2
la t0,array
loop2:
beq t3,t4,somewhere
addi t5,t0,4
lw t6,0(t0)
lw a1,0(t5)
blt t6,a1,afterif
sw a1,0(t0)
sw t6,0(t5)
afterif:
addi t0,t0,4
addi t3,t3,1
j loop2
somewhere:
addi t2,t2,1
j loop1
end:
li a7,93
ecall

