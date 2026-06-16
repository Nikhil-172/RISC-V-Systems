.section .data
array: .word 10,10,10,10,10
size: .word 5

.section .text
.global main

main:
la t0,array
lw t1,size
li t2,0
li t3,0
loop:
beq t2,t1,end
bne t2,t3,odd
lw t5,0(t0)
addi t5,t5,1
sw t5,0(t0)
addi t0,t0,4
addi t2,t2,1
addi t3,t3,2
j loop
odd:
lw t5,0(t0)
addi t5,t5,-1
sw t5,0(t0)
addi t0,t0,4
addi t2,t2,1
j loop

end:
li a7,93
ecall

li a7,93
ecall
