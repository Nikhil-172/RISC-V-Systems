.section .text
.global main

main:
	# Write code here to jump to supervisor mode

	li t0,(1<<11)
	csrs mstatus,t0

	li t0,(1<<12)
	csrc mstatus,t0

	la t0,supervisor
	csrw mepc,t0

	mret

supervisor: 
################ Initialize your page tables here ################

la t0,l3_pt
la t1,l2_pt
srli t1,t1,2
ori t1,t1,1
sd	t1,0(t0)

la t0,l2_pt
la t1,l1_pt_1
srli t1,t1,2
ori t1,t1,1
sd t1,0(t0)

la t1,l1_pt_2
srli t1,t1,2
ori t1,t1,1
sd t1,16(t0)

la t0,l1_pt_1
la t1,l0_pt_1
srli t1,t1,2
ori t1,t1,1
sd t1,0(t0)

la t0,l1_pt_2
la t1,l0_pt_2
srli t1,t1,2
ori t1,t1,1
li t2,2368
add t0,t0,t2
sd t1,0(t0)

la t0,l0_pt_1
la t1,user_code
srli t1,t1,2
ori t1,t1,0xDB
sd t1,0(t0)

li t1,0xA5002000
srli t1,t1,2
ori t1,t1,0xD7
sd t1,8(t0)

la t0,l0_pt_2
la t1,main
srli t1,t1,2
ori t1,t1,0xCB
sd t1,0(t0)

li t0,(9<<60)
la t1,l3_pt
srli t1,t1,12
or t0,t0,t1

la t1,satp_config
sd t0,0(t1)



####################################################################

	# Prepare a jump to user mode
	li t0,0x100
	csrc sstatus,t0


################ DO NOT MODIFY THESE INSTRUCTIONS ################
	la t1, satp_config # load satp val
	ld t2, 0(t1)
	sfence.vma zero, zero
	csrrw zero, satp, t2
	sfence.vma zero, zero

	li t4, 0
	csrrw zero, sepc, t4
	sret
#################################################################### 

.align 12
user_code:
# Write user code here that does the following:
    # 1. Initialize four variables var1 , var2 , var3 , var4 in the data section with values 1 , 2 , 3 , 4.
    # 2. The user_code must load these variables into t1 , t2 , t3 , t4 registers (for reading during debug mode) and then loop back to itself.
	la t0,var1
	ld t1,0(t0)

	la t0,var2
	ld t2,0(t0)

	la t0,var3
	ld t3,0(t0)

	la t0,var4
	ld t4,0(t0)

	loop:
		j loop

# Don't forget to align the data section and user_code propely. For assembly directive usage, use the last reference given.


.section .data 
.align 12

var1: .dword 1
var2: .dword 2
var3: .dword 3
var4: .dword 4

.align 12

l3_pt: .zero 4096
l2_pt: .zero 4096
l1_pt_1: .zero 4096
l1_pt_2: .zero 4096
l0_pt_1: .zero 4096
l0_pt_2: .zero 4096

satp_config: .dword  
# Set appropriate value for satp here.

