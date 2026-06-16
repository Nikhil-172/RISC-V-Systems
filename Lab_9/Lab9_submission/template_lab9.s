
.section .text
.global main



main:
    # Prepare jump to super mode
    li t1, 1
    slli t1, t1, 11   #mpp_mask
    csrs mstatus, t1
    
    la t4, supervisor       #load address of user-space code
    csrrw zero, mepc, t4    #set mepc to user code
    
    la t5, page_fault_handler
    csrw mtvec, t5
   
    mret

supervisor:
################## Setting up page tables ##############
    # Set value in PTE2 (Initial Mapping)
    li a0,0x81000000
    li a1, 0x82000
    slli a1, a1, 0xa
    ori a1, a1, 0x01 # | - | - | - |V
    sd a1, 16(a0)

    # To set V.A 0x0 -> P.A 0x0
    li a1, 0x82001
    slli a1, a1, 0xa
    ori a1, a1, 0x01 # | - | - | - |V
    sd a1, 0(a0)

    # Set value in PTE1 (Initial Mapping)
    li a0,0x82000000
    li a1, 0x83000
    slli a1, a1, 0xa
    ori a1, a1, 0x01 # | - | - | - |V
    sd a1, 0(a0)

    # Set Frame number in PTE0 (Initial Mapping)
    li a0,0x83000000
    li a1, 0x80000
    slli a1, a1, 0xa
    ori a1, a1, 0xef # D | A | G | - | X | W | R |V
    sd a1, 0(a0)

    li a1, 0x80001
    slli a1, a1, 0xa
    ori a1, a1, 0xef # D | A | G | - | X | W | R |V
    sd a1, 8(a0)

    # Set value in PTE1 (Code Mapping)
    li a0,0x82001000
    li a1, 0x83001
    slli a1, a1, 0xa
    ori a1, a1, 0x01 # | - | - | - |V
    sd a1, 0(a0)

    # Set value in PTE0 (Code Mapping)
    li a0,0x83001000
    li a1, 0x80001
    slli a1, a1, 0xa
    ori a1, a1, 0xfb # D | A | G | U | X | - | R |V
    sd a1, 0(a0)

    # Data Mapping
    li a1, 0x80002
    slli a1, a1, 0xa
    ori a1, a1, 0xf7 # D | A | G | U | - | W | R |V
    sd a1, 8(a0)
    

####################################################################

    # Prepare jump to user mode
    li t1, 0
    slli t1, t1, 8   #spp_mask
    csrs sstatus, t1

    # Configure satp
    la t1, satp_config 
    ld t2, 0(t1)
    sfence.vma zero, zero
    csrrw zero, satp, t2
    sfence.vma zero, zero

    li t4, 0       # load VA address of user-space code
    csrrw zero, sepc, t4    # set sepc to user code
    
    sret



###################################################################
##################### ADD CODE ONLY HERE  #########################
###################################################################
.align 4
page_fault_handler:
    j handler

    .align 3
    reg_save: .space 128
    next_free_page: .dword 0x80003000
    l0_free_pt: .dword 0x83002000

    handler:
    csrw mscratch, t0
    la t0,reg_save
    sd t1,8(t0)
    sd t2,16(t0)
    sd t3,24(t0)
    sd t4,32(t0)
    sd t5,40(t0)
    sd t6,48(t0)
    sd a0,56(t0)
    sd a1,64(t0)
    sd a2,72(t0)
    sd a3,80(t0)
    sd a4,88(t0)
    sd a5,96(t0)
    sd a6,104(t0)
    csrr t1,mscratch
    sd t1,0(t0)

    csrr t0,mcause
    li t1,12
    beq t0,t1,inst_pf
    li t1,13
    beq t0,t1,data_pf
    li t1,15
    beq t0,t1,data_pf

    j restore_and_return

    inst_pf:
    csrr t0,mtval
    srli t1,t0,21
    li t2,0x1FF
    and t1,t1,t2

    srli t3,t0,12
    and t3,t3,t2

    li t4,0x82001000
    slli t1,t1,3
    add t4,t4,t1
    ld t5,0(t4)
    andi t6,t5,1
    bne zero,t6,inst_l1_valid

    la t0,l0_free_pt
    ld t6,0(t0)
    li a0,0x1000
    add a1,a0,t6
    sd a1,0(t0)

    mv a1,t6

    inst_clear_pt:

    sd zero,0(t6)
    addi t6,t6,8
    addi a0,a0,-8
    bne zero,a0,inst_clear_pt

    srli t6,a1,12
    slli t6,t6,10
    ori t6,t6,1
    sd t6,0(t4)
    mv t5,t6

    inst_l1_valid:

    srli t5,t5,10
    slli t5,t5,12

    slli t3,t3,3
    add t2,t5,t3

    la t0,next_free_page
    ld t6,0(t0)
    li t3,0x1000
    add t1,t6,t3
    sd t1,0(t0)

    mv a2,t6
    li a0,0x80001000
    #t3=4096
    copy_page:
    ld a1,0(a0)
    sd a1,0(t6)
    addi t3,t3,-8
    addi a0,a0,8
    addi t6,t6,8
    bne zero,t3,copy_page

    srli t6,a2,12
    slli t6,t6,10
    ori t6,t6,0xFB
    sd t6,0(t2)

    j restore_and_return

    data_pf:

    csrr t0,mtval
    srli t1,t0,21
    li t2,0x1FF
    and t1,t1,t2

    srli t3,t0,12
    and t3,t3,t2

    li t4,0x82001000
    slli t1,t1,3
    add t4,t4,t1
    ld t5,0(t4)
    andi t6,t5,1
    bne zero,t6,data_l1_valid

    la t0,l0_free_pt
    ld t6,0(t0)
    li a0,0x1000
    add a1,a0,t6
    sd a1,0(t0)

    mv a1,t6

    data_clear_pt:

    sd x0,0(t6)
    addi t6,t6,8
    addi a0,a0,-8
    bne zero,a0,data_clear_pt

    srli t6,a1,12
    slli t6,t6,10
    ori t6,t6,1
    sd t6,0(t4)
    mv t5,t6

    data_l1_valid:

    srli t5,t5,10
    slli t5,t5,12

    slli t3,t3,3
    add t2,t5,t3

    li t0,0x80002000
    srli t6,t0,12
    slli t6,t6,10
    ori t6,t6,0xF7
    sd t6,0(t2)

    j restore_and_return

    restore_and_return:
    sfence.vma zero, zero
    la t0, reg_save
    ld t1, 8(t0)
    ld t2, 16(t0)
    ld t3, 24(t0)
    ld t4, 32(t0)
    ld t5, 40(t0)
    ld t6, 48(t0)
    ld a0, 56(t0)
    ld a1, 64(t0)
    ld a2, 72(t0)
    ld a3, 80(t0)
    ld a4, 88(t0)
    ld a5, 96(t0)
    ld a6, 104(t0)
    ld t0, 0(t0)
    
    mret


###################################################################
###################################################################



.align 12
user_code:
    la t1,var_count
    lw t2, 0(t1)
    addi t2, t2, 1
    sw t2, 0(t1)

    la t5, code_jump_position
    lw t3, 0(t5)
    li t4, 0x2000
    add t3, t3, t4
    sw t3, 0(t5)
    
    jalr x0, t3


.data
.align 12
var_count:  .word  0
code_jump_position: .word 0x0000


.align 8
# Value to set in satp
satp_config: .dword 0x8000000000081000
