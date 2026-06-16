.section .text
.global _start

_start:
    # --- Test 1: mul (Low 32 bits) ---
    # 500 * 10 = 5000 (0x1388)
    li t0, 500
    li t1, 10
    mul a0, t0, t1        # a0 should be 0x00001388

    # --- Test 2: mulh (High 32 bits, Signed) ---
    # Multiply two large negative numbers
    # -2 * -2 = 4 (High bits should be 0)
    li t0, -2
    li t1, -2
    mulh a1, t0, t1       # a1 should be 0x00000000
    mul  a2, t0, t1       # a2 should be 0x00000004

    # --- Test 3: mulhu (High 32 bits, Unsigned) ---
    # 0xFFFFFFFF * 0xFFFFFFFF
    # As unsigned: (2^32 - 1)^2 = 2^64 - 2^33 + 1
    # High bits should be 0xFFFFFFFE
    li t0, -1             # Loads 0xFFFFFFFF
    li t1, -1             # Loads 0xFFFFFFFF
    mulhu a3, t0, t1      # a3 should be 0xFFFFFFFE
    mul   a4, t0, t1      # a4 should be 0x00000001

    # --- Test 4: mulhsu (High 32 bits, Signed x Unsigned) ---
    # rs1 = -1 (Signed), rs2 = 2 (Unsigned)
    # Result: -2. 
    # In 64-bit: 0xFFFFFFFFFFFFFFFE
    li t0, -1             # rs1: 0xFFFFFFFF
    li t1, 2              # rs2: 0x00000002
    mulhsu a5, t0, t1     # a5 should be 0xFFFFFFFF (High 32 bits of -2)

    # Infinite loop to end test
    ebreak
loop:
    j loop