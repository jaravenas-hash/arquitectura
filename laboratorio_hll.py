# Laboratorio MIPS - Referencia HLL (Python)
# Problema: analizar 8 mediciones de temperatura (enteros).
# Calcula suma, promedio (division entera), maximo y cuantas mediciones
# superan el promedio. Luego decide con una seleccion.

def suma(arr, n):
    total = 0
    i = 0
    while i != n:
        total = total + arr[i]
        i = i + 1
    return total


def main():
    arr = [23, 17, 31, 8, 45, 12, 29, 36]
    n = 8

    total = suma(arr, n)                 # llamada a funcion

    # promedio por restas sucesivas (division entera)
    resto = total
    promedio = 0
    while n <= resto:
        resto = resto - n
        promedio = promedio + 1

    maximo = arr[0]
    sobre = 0
    i = 0
    while i != n:
        x = arr[i]
        if maximo < x:
            maximo = x
        if promedio < x:
            sobre = sobre + 1
        i = i + 1

    print("Suma:", total)
    print("Promedio:", promedio)
    print("Maximo:", maximo)
    print("Sobre el promedio:", sobre)
    if sobre * 2 >= n:
        print("Al menos la mitad sobre el promedio")
    else:
        print("Menos de la mitad sobre el promedio")


main()
