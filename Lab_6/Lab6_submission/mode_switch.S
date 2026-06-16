.section .data
.align 3
A: .dword 3
B: .dword 4


.section .text
.global main

main:
# Configure CSR registers (medeleg, mstatus, mepc, mtvec, stvec etc.)

la t0,ucode
csrw mepc,t0

li t0,3
slli t0,t0,11
csrc mstatus,t0

la t0,mtrap_handler
csrw mtvec,t0

la t0,strap_handler
csrw stvec,t0

li t0,1
slli t0,t0,8
csrs medeleg,t0

# Execute mret to initiate downward transition to User code
mret


.align 4
mtrap_handler:

csrr t6,mstatus

# Process traps originating from the strap_handler
# Perform the multiplication operation
mul a1,a1,a2
# Flip a0 to 0
li a0,0

# Set mepc back to strap_handler and execute mret

la t0,strap_handler
csrw mepc,t0

li t0,1
slli t0,t0,11
csrs mstatus,t0

li t0,1
slli t0,t0,12
csrc mstatus,t0

mret


scode:

la t0,ucode1
csrw sepc,t0

li t0,3
slli t0,t0,11
csrc sstatus,t0

# Execute sret to initiate transition to User mode after setting the CSRs
sret
.align 4

strap_handler:
# The Dispatcher

csrr t6,sstatus

# Check if a0 == 0 or a0 == 1
# If a0 == 0: jump to scode (to setup S to U transition)
beq a0,x0,scode

# If a0 == 1: execute ecall to jump up to mtrap_handler
ecall

ucode:
# Note: Handle initial variable loading here if using a single User block
li a0,0
ld a1,A
ld a2,B
ecall

ucode1:
# Perform the addition operation
add a1,a1,a2
# Flip a0 to 1
li a0,1
# The ecall should invoke the supervisor’s trap handler
ecall
