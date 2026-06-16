.section .text
.global _start

_start:
    # ------------------------------------------------------------------
    # TEST 1: LUI and Basic Arithmetic (Error Code 0x11)
    # ------------------------------------------------------------------
    # We use 'li' which the assembler splits into lui/addi
    li x1, 0x12345678       
    lui x2, 0x12345         # Manual LUI
    addi x2, x2, 0x678      # Manual ADDI
    bne x1, x2, fail_1      # If x1 != x2, LUI or ADDI logic is broken

    # ------------------------------------------------------------------
    # TEST 2: Load-Use Hazard Stall (Error Code 0x22)
    # ------------------------------------------------------------------
    la x5, test_data        # Load address of data section
    lw x6, 0(x5)            # Load 0xDEADBEEF into x6
    addi x7, x6, 1          # x7 = x6 + 1 (Should be 0xDEADBEF0)
    
    # Logic: In a 2-stage pipeline, x6 is not ready until the end of Stage 2.
    # If your Hazard Unit doesn't STALL, x7 will use the OLD value of x6.
    li x8, 0xDEADBEF0
    bne x7, x8, fail_2

    # ------------------------------------------------------------------
    # TEST 3: Branch Flush (Error Code 0x33)
    # ------------------------------------------------------------------
    addi x10, x0, 1
    addi x11, x0, 1
    addi x12, x0, 0         # Clear x12
    beq x10, x11, branch_target 
    addi x12, x0, 0x123     # THIS INSTRUCTION SHOULD BE FLUSHED/SKIPPED
branch_target:
    # If your flush mechanism failed, x12 will be 0x123 instead of 0
    li x13, 0x123
    beq x12, x13, fail_3

    # ------------------------------------------------------------------
    # TEST 4: Store/Load Consistency (Error Code 0x44)
    # ------------------------------------------------------------------
    li x20, 0x55AA
    sw x20, 4(x5)           # Store to second word of test_data
    lw x21, 4(x5)           # Load it back
    bne x20, x21, fail_4

    # ------------------------------------------------------------------
    # TEST 5: Signed vs Unsigned Comparison (Error Code 0x55)
    # ------------------------------------------------------------------
    li x22, -1              # 0xFFFFFFFF
    li x23, 1               # 0x00000001
    slt x24, x22, x23       # Signed: -1 < 1 is TRUE (1)
    sltu x25, x22, x23      # Unsigned: MaxInt > 1 is FALSE (0)
    
    li x26, 1
    bne x24, x26, fail_5    # x24 should be 1
    bne x25, x0, fail_5     # x25 should be 0

    # ------------------------------------------------------------------
    # SUCCESS: If you get here, everything passed!
    # ------------------------------------------------------------------
success:
    li x15, 1               # x15 = 1 means PASS
    ebreak
    j success

    # ------------------------------------------------------------------
    # FAILURE HANDLERS
    # ------------------------------------------------------------------
fail_1: li x15, 0x11        # LUI/Arithmetic Failure
    j end
fail_2: li x15, 0x22        # Hazard/Stall Failure
    j end
fail_3: li x15, 0x33        # Branch/Flush Failure
    j end
fail_4: li x15, 0x44        # Memory Failure
    j end
fail_5: li x15, 0x55        # Comparison Failure
    j end

end:
    ebreak
    j end

.section .data
test_data:
    .word 0xDEADBEEF
    .word 0x00000000