# =====================================================================
# LABORATORIO MIPS - Version LLL (assembler MIPS32, emulador MARS)
# Analisis de 8 temperaturas: calcula suma, promedio, maximo y
# cuantas temperaturas superan el promedio.
#
# MAPA DE REGISTROS (que guarda cada uno)
#   $s0 = direccion donde empieza el arreglo (arr)
#   $s1 = n, la cantidad de datos (8)
#   $s2 = suma total
#   $s3 = promedio
#   $s4 = maximo
#   $s5 = contador de temperaturas sobre el promedio
#   $t0 - $t5 = registros temporales (contador i, calculos intermedios)
#   $a0, $a1 = argumentos que se le pasan a una funcion
#   $v0 = valor que devuelve una funcion (y numero de servicio de syscall)
#   $ra = direccion de retorno (a donde vuelve la funcion al terminar)
# =====================================================================

# ---------------------------------------------------------------------
# SEGMENTO DE DATOS: aqui se guardan las variables y los textos
# ---------------------------------------------------------------------
        .data
arr:    .word 23, 17, 31, 8, 45, 12, 29, 36   # arreglo con las 8 temperaturas
n:      .word 8                               # cantidad de datos
m_sum:  .asciiz "Suma: "                      # textos que se imprimen al final
m_prom: .asciiz "\nPromedio: "                # (\n = salto de linea)
m_max:  .asciiz "\nMaximo: "
m_sob:  .asciiz "\nSobre el promedio: "
m_si:   .asciiz "\nAl menos la mitad sobre el promedio\n"
m_no:   .asciiz "\nMenos de la mitad sobre el promedio\n"

# ---------------------------------------------------------------------
# SEGMENTO DE CODIGO: aqui estan las instrucciones
# ---------------------------------------------------------------------
        .text
        .globl main
main:
        # --- PASO 1: cargar los datos en registros ---
        la   $s0, arr             # $s0 = direccion base del arreglo
        la   $t9, n               # $t9 = direccion de la variable n
        lw   $s1, 0($t9)          # $s1 = n (lee el 8 desde memoria)

        # --- PASO 2: llamar a la funcion suma(arr, n) ---
        add  $a0, $s0, $zero      # argumento 1 = direccion del arreglo
        add  $a1, $s1, $zero      # argumento 2 = n
        jal  suma                 # salta a "suma" y guarda el retorno en $ra
        add  $s2, $v0, $zero      # $s2 = resultado de la funcion (la suma)

        # --- PASO 3: calcular el promedio por restas sucesivas ---
        # idea: promedio = cuantas veces cabe n dentro de la suma
        add  $t0, $s2, $zero      # resto = suma
        addi $s3, $zero, 0        # promedio = 0
div_lp: slt  $t1, $t0, $s1        # $t1 = 1 si resto < n
        bne  $t1, $zero, div_fin  # si resto < n, ya terminamos de restar
        sub  $t0, $t0, $s1        # resto = resto - n
        addi $s3, $s3, 1          # promedio = promedio + 1
        j    div_lp               # volver a repetir

        # --- PASO 4: recorrer el arreglo buscando maximo y contando ---
div_fin:
        lw   $s4, 0($s0)          # maximo = arr[0] (empezamos con el primero)
        addi $s5, $zero, 0        # sobre = 0 (contador)
        addi $t0, $zero, 0        # i = 0 (indice)
loop:   beq  $t0, $s1, fin        # si i == n, terminamos el recorrido
        sll  $t1, $t0, 2          # $t1 = i * 4 (cada dato ocupa 4 bytes)
        add  $t1, $s0, $t1        # $t1 = direccion de arr[i]
        lw   $t2, 0($t1)          # $t2 = x = arr[i]
        slt  $t3, $s4, $t2        # $t3 = 1 si maximo < x
        beq  $t3, $zero, nomax    # si NO es mayor, saltar
        add  $s4, $t2, $zero      # maximo = x
nomax:  slt  $t3, $s3, $t2        # $t3 = 1 si promedio < x
        beq  $t3, $zero, nosob    # si NO supera el promedio, saltar
        addi $s5, $s5, 1          # sobre = sobre + 1
nosob:  addi $t0, $t0, 1          # i = i + 1
        j    loop                 # volver al inicio del ciclo

        # --- PASO 5: imprimir los resultados ---
        # syscall 4 = imprimir texto (direccion en $a0)
        # syscall 1 = imprimir numero entero (valor en $a0)
fin:    la   $a0, m_sum           # texto "Suma: "
        addi $v0, $zero, 4        # servicio 4: imprimir texto
        syscall
        add  $a0, $s2, $zero      # numero a imprimir = suma
        addi $v0, $zero, 1        # servicio 1: imprimir entero
        syscall
        la   $a0, m_prom          # texto "Promedio: "
        addi $v0, $zero, 4
        syscall
        add  $a0, $s3, $zero      # numero a imprimir = promedio
        addi $v0, $zero, 1
        syscall
        la   $a0, m_max           # texto "Maximo: "
        addi $v0, $zero, 4
        syscall
        add  $a0, $s4, $zero      # numero a imprimir = maximo
        addi $v0, $zero, 1
        syscall
        la   $a0, m_sob           # texto "Sobre el promedio: "
        addi $v0, $zero, 4
        syscall
        add  $a0, $s5, $zero      # numero a imprimir = cantidad sobre promedio
        addi $v0, $zero, 1
        syscall

        # --- PASO 6: decidir que mensaje final mostrar ---
        # condicion: sobre * 2 >= n  (al menos la mitad)
        sll  $t4, $s5, 1          # $t4 = sobre * 2
        slt  $t5, $t4, $s1        # $t5 = 1 si sobre*2 < n
        bne  $t5, $zero, menos    # si es menos de la mitad, ir a "menos"
        la   $a0, m_si            # mensaje: "Al menos la mitad..."
        j    imprime              # saltar para no pisar el otro mensaje
menos:  la   $a0, m_no            # mensaje: "Menos de la mitad..."
imprime:
        addi $v0, $zero, 4        # servicio 4: imprimir texto
        syscall
        addi $v0, $zero, 10       # servicio 10: terminar el programa
        syscall

# ---------------------------------------------------------------------
# FUNCION suma(arr, n)
#   Entrada: $a0 = direccion del arreglo, $a1 = n
#   Salida:  $v0 = suma de todos los elementos
# ---------------------------------------------------------------------
suma:   addi $v0, $zero, 0        # total = 0
        addi $t0, $zero, 0        # i = 0
s_lp:   beq  $t0, $a1, s_fin      # si i == n, terminar
        sll  $t1, $t0, 2          # $t1 = i * 4
        add  $t1, $a0, $t1        # $t1 = direccion de arr[i]
        lw   $t2, 0($t1)          # $t2 = arr[i]
        add  $v0, $v0, $t2        # total = total + arr[i]
        addi $t0, $t0, 1          # i = i + 1
        j    s_lp                 # repetir
s_fin:  jr   $ra                  # volver a quien llamo a la funcion
