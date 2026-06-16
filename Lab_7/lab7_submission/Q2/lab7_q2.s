.section .data
.global ans # need to declare as a global variable
ans: .space 40
invert: .space 28
.section .text
.global decrypt # need to declare as a global variable
decrypt:

#build inverted table

la t0,invert
la t1,substitution
li t2,0
li t3,26

loop:
beq t2,t3,done

li t4,0
lb t4,0(t1)

li t5,'a'
sub t4,t4,t5
add t4,t4,t0
add t5,t5,t2
sb t5,0(t4)

addi t2,t2,1
addi t1,t1,1
j loop

#decipher given text
done:
li t0,'\0'
ld t1,cipher_text
la t2,ans
lb t3,0(t1)
la t6,invert

loop2:
beq t3,t0,end

li t4,'a'
sub t3,t3,t4
add t3,t3,t6
lb t5,0(t3)
sb t5,0(t2)

addi t1,t1,1
addi t2,t2,1
lb t3,0(t1)
j loop2


end:
#append null character
sb t3,0(t2)
# perform decryption over the string cipher_text
ret