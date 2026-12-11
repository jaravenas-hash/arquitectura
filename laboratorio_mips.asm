# Laboratorio MIPS - Version LLL
# Analisis de 8 temperaturas: suma, promedio, maximo, cantidad sobre promedio.

        .data
arr:    .word 23, 17, 31, 8, 45, 12, 29, 36
n:      .word 8
m_sum:  .asciiz "Suma: "
m_prom: .asciiz "\nPromedio: "
m_max:  .asciiz "\nMaximo: "
m_sob:  .asciiz "\nSobre el promedio: "
m_si:   .asciiz "\nAl menos la mitad sobre el promedio\n"
m_no:   .asciiz "\nMenos de la mitad sobre el promedio\n"

        .text
        .globl main
main:
        la   $s0, arr             
        la   $t9, n
        lw   $s1, 0($t9)          

        add  $a0, $s0, $zero      
        add  $a1, $s1, $zero      
        jal  suma                 
        add  $s2, $v0, $zero      

        # promedio por restas 
        add  $t0, $s2, $zero      
        addi $s3, $zero, 0        
div_lp: slt  $t1, $t0, $s1        
        bne  $t1, $zero, div_fin
        sub  $t0, $t0, $s1        
        addi $s3, $s3, 1          
        j    div_lp
div_fin:
        lw   $s4, 0($s0)          
        addi $s5, $zero, 0       
        addi $t0, $zero, 0        
loop:   beq  $t0, $s1, fin       
        sll  $t1, $t0, 2          
        add  $t1, $s0, $t1        
        lw   $t2, 0($t1)          
        slt  $t3, $s4, $t2   
        beq  $t3, $zero, nomax
        add  $s4, $t2, $zero      
nomax:  slt  $t3, $s3, $t2        
        beq  $t3, $zero, nosob
        addi $s5, $s5, 1          
nosob:  addi $t0, $t0, 1          
        j    loop

fin:    la   $a0, m_sum
        addi $v0, $zero, 4
        syscall
        add  $a0, $s2, $zero
        addi $v0, $zero, 1
        syscall
        la   $a0, m_prom
        addi $v0, $zero, 4
        syscall
        add  $a0, $s3, $zero
        addi $v0, $zero, 1
        syscall
        la   $a0, m_max
        addi $v0, $zero, 4
        syscall
        add  $a0, $s4, $zero
        addi $v0, $zero, 1
        syscall
        la   $a0, m_sob
        addi $v0, $zero, 4
        syscall
        add  $a0, $s5, $zero
        addi $v0, $zero, 1
        syscall

        sll  $t4, $s5, 1          
        slt  $t5, $t4, $s1        
        bne  $t5, $zero, menos
        la   $a0, m_si
        j    imprime
menos:  la   $a0, m_no
imprime:
        addi $v0, $zero, 4
        syscall
        addi $v0, $zero, 10       
        syscall

# int suma(int *arr, int n)   
suma:   addi $v0, $zero, 0        
        addi $t0, $zero, 0        
s_lp:   beq  $t0, $a1, s_fin
        sll  $t1, $t0, 2
        add  $t1, $a0, $t1
        lw   $t2, 0($t1)
        add  $v0, $v0, $t2        
        addi $t0, $t0, 1
        j    s_lp
s_fin:  jr   $ra
