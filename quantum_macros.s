.macro qh rd, qs1
    .word (0x00 << 25) | (\qs1 << 15) | (0x0 << 12) | (\rd << 7) | 0x0B
.endm

.macro qx rd, qs1  
    .word (0x01 << 25) | (\qs1 << 15) | (0x0 << 12) | (\rd << 7) | 0x0B
.endm

.macro qcnot rd, qs2, qs1
    .word (0x10 << 25) | (\qs2 << 20) | (\qs1 << 15) | (0x1 << 12) | (\rd << 7) | 0x0B  
.endm
