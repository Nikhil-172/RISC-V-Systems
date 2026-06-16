.section .data
A: .word 1,2,3,4,5,6,7,8,9
B: .word 2,4,6,8,10,12,14,16,18
C: .word 0,0,0,0,0,0,0,0,0
n: .word 3
m: .word 3

.section .text
.global main

main:
la a0,A
la a1,B
la a2,C
lw t0,n
li t1,0
loop1:
beq t1,t0,end
li t2,0
loop2:
beq t2,t0,there
li t3,0
li t4,0
loop3:
beq t3,t0,where
mul t5,t1,t0
add t5,t5,t3
slli t5,t5,2
add t5,t5,a0
lw a3,0(t5)
mul t6,t3,t0
add t6,t6,t2
slli t6,t6,2
add t6,t6,a1
lw a4,0(t6)
mul a5,a3,a4
add t4,t4,a5
addi t3,t3,1
j loop3
where:
mul t5,t1,t0
add t5,t5,t2
slli t5,t5,2
add t5,t5,a2
sw t4,0(t5)
addi t2,t2,1
j loop2
there:
addi t1,t1,1
j loop1
end:
li a7,93
ecall

