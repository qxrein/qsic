.section .text
.global _start

_start:
    li x1, 0x1000
    li x2, 0x2000
    
    .word 0x0000000B  # H q5
    
    .word 0x02050B0B  # X q6
    
    .word 0x2065138B  # CNOT q7, q6, q5
    
    li a7, 93
    li a0, 0
    ecall

.section .data
quantum_state:
    .quad 0, 0, 0, 0
