.section .data
A: .word 12
B: .word 8
results: .word 0,0,0,0,0

.section .text
.global main

main:
lw t0,A
lw t1,B
add t2,t0,t1
la t3,results
sw t2,0(t3)
sub t2,t0,t1
addi t3,t3,4
sw t2,0(t3)
and t2,t0,t1
addi t3,t3,4
sw t2,0(t3)
or t2,t0,t1
addi t3,t3,4
sw t2,0(t3)
not t2,t0
xor t2,t2,t1
addi t3,t3,4
sw t2,0(t3)

li a7,93
ecall
