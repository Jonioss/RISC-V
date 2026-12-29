start:
    addi x1, x0, 0    # x1 = 0
    addi x10, x0, 1    # x10 = 1
    nop
    nop
    nop
    sw x10, 12(x0)    # store 1 to memory[0+12]
    addi x10, x10, 11    # x10 = 12, where to stop loop
    addi x5, x0, 0    # x5 = 0

loop:
    addi x3, x0, 4    # x3 = 4
    addi x8, x0, -1    # x8 = -1
    lw x7, 12(x0)    # x7 = 1 from memory[0+12]
    nop
    nop
    add x6, x3, x8    # x6 = 3
    add x5, x5, x7    # x5 += 1
    nop
    nop
    nop
    add x5, x5, x6    # x5 += 3
    nop
    nop
    nop
    blt x5, x10, loop
    nop
    nop
    nop
    
finish:
    addi x16, x0, 13
    addi x17, x0, 13
    addi x18, x0, 13
    addi x19, x0, 13
    
end:
    jal x0, end     # infinite end loop