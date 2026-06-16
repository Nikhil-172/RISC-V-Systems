.section .text.init
.global _start
_start:
# 1. Initialize Stack Pointer (sp)
la sp,_stack_low
# 2. Setup Trap Vectors (mtvec)
la t0,mtrap_handler
csrw mtvec,t0

# 3. Prepare transition to User Mode (mstatus and mepc)
la t0,ucode
csrw mepc,t0

li t0,3
slli t0,t0,11
csrc mstatus,t0

# 4. Execute mret to jump to ucode
    mret

.section .text
.align 4
mtrap_handler:
# --- Context Saving ---
# Save registers used in ucode. In the ideal case should save all registers.
addi sp,sp,-16
sd t0,0(sp)
sd t1,8(sp)

# --- Decode mcause ---
# Implement logic to handle causes 2, 3, 4, 5, 8
csrr t0,mcause

li t2,8
beq t0,t2,ecall
li t2,2
beq t0,t2,illegal_instruction
li t2,4
beq t0,t2,misaligned_loads
li t2,5
beq t0,t2,access_faults

#ebreak
li a0,0
li t1,0xF
add a0,a0,t1
li t1,0xE
slli t1,t1,4
add a0,a0,t1
li t1,0xE
slli t1,t1,8
add a0,a0,t1
li t1,0xB
slli t1,t1,12
add a0,a0,t1

csrr t1,mepc
addi t1,t1,4
csrw mepc,t1
j end

ecall:
li a0,0
li t1,0xD
add a0,a0,t1
li t1,0xE
slli t1,t1,4
add a0,a0,t1
li t1,0xE
slli t1,t1,8
add a0,a0,t1
li t1,0xF
slli t1,t1,12
add a0,a0,t1

csrr t1,mepc
addi t1,t1,4
csrw mepc,t1
j end

illegal_instruction:
csrr t1,mepc
addi t1,t1,4
csrw mepc,t1
csrr s9,mtval
j end

misaligned_loads:
csrr t1,mepc
addi t1,t1,4
csrw mepc,t1
csrr s10,mtval
j end

access_faults:
csrr t1,mepc
addi t1,t1,4
csrw mepc,t1
csrr s11,mtval
j end

# --- Context Restoration ---
end:
ld t0,0(sp)
ld t1,0(sp)
addi sp,sp,16
mret

ucode:
    # --- Sequence of Exception Tests ---
    # Trigger exceptions one after another to test your handler logic
    .word 0x00000000

    ebreak
    .align 2
    la t0, ucode
    ld t0, 0(t0)

    li t0, 0x0 
    ld t1, 0(t0)

    ecall
    j .

.section .bss
.align 16
_stack_low:
.space 4096
_stack_top: