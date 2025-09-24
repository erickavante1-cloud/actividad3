// =========================================================
// Archivo: actividad_3.s
// Descripción: Programa en Ensamblador para STM32F103C8
// =========================================================

// === Definiciones de Periféricos ===
.equ GPIOA_BASE, 0x40010800
.equ GPIOA_CRL, GPIOA_BASE + 0x00
.equ GPIOA_CRH, GPIOA_BASE + 0x04
.equ GPIOA_IDR, GPIOA_BASE + 0x08
.equ GPIOA_ODR, GPIOA_BASE + 0x0C
.equ RCC_BASE, 0x40021000
.equ RCC_APB2ENR, RCC_BASE + 0x18

// === Definiciones de la Memoria ===
.equ NUMEROS_SRAM, 0x20000100
.equ TAMANO_BUFFER, 100
.equ SEMILLA_REG, 0x20000000
.equ BANDERA_REG, 0x20000004

.section .text
.thumb
.global main

// === Rutina Principal ===
main:
    // Configuración inicial (GPIO y RCC)
    ldr r0, =RCC_APB2ENR
    ldr r1, [r0]
    orr r1, r1, #0x00000004  // Habilitar reloj para GPIOA
    str r1, [r0]

    ldr r0, =GPIOA_CRL
    ldr r1, [r0]
    bic r1, r1, #0x00000FF0  // Limpiar bits para PA1 (entrada) y PA2 (entrada)
    orr r1, r1, #0x00000880   // Configurar PA1 y PA2 como entrada con pull-up/pull-down
    str r1, [r0]

    ldr r0, =GPIOA_CRL
    ldr r1, [r0]
    bic r1, r1, #0x0000000F  // Limpiar bits para PA0
    orr r1, r1, #0x00000003   // Configurar PA0 como salida
    str r1, [r0]

    // Inicializar LED (PA0) y bandera
    ldr r0, =GPIOA_ODR
    ldr r1, [r0]
    bic r1, r1, #0x00000001  // Apagar el LED (bit 0)
    str r1, [r0]

    ldr r0, =BANDERA_REG
    mov r1, #0x00
    str r1, [r0]             // Bandera = 0 (No hay números generados)

bucle_principal:
    // Leer la combinación de entrada (PA1 y PA2)
    ldr r0, =GPIOA_IDR
    ldr r1, [r0]
    and r1, r1, #0x00000006  // Aislar los bits 1 y 2
    mov r2, r1
    lsr r2, r2, #1           // Desplazar para comparar
    and r2, r2, #0x00000003

    cmp r2, #0x01            // ¿Es "01"?
    beq generar_numeros

    cmp r2, #0x02            // ¿Es "10"?
    beq ordenar_numeros

    cmp r2, #0x00            // ¿Es "00"?
    beq reset_programa

    b bucle_principal        // Permanecer en el bucle

// =========================================================
// Rutina para Generar 100 Números
// =========================================================
generar_numeros:
    ldr r0, =SEMILLA_REG
    ldr r1, =0x12345678      // Semilla inicial
    str r1, [r0]

    ldr r4, =NUMEROS_SRAM
    mov r5, #0

generar_bucle:
    ldr r0, =SEMILLA_REG
    ldr r1, [r0]
    lsr r1, r1, #1
    ldr r2, =0x1234          // Cargar el valor en un registro auxiliar
    add r1, r1, r2           // Sumar el registro auxiliar
    str r1, [r0]
    
    // Almacenar el número
    str r1, [r4]
    add r4, r4, #4
    add r5, r5, #1
    cmp r5, #TAMANO_BUFFER
    bne generar_bucle

    // Operación completada: encender LED y actualizar bandera
    ldr r0, =GPIOA_ODR
    ldr r1, [r0]
    orr r1, r1, #0x00000001  // Encender LED (PA0)
    str r1, [r0]

    ldr r0, =BANDERA_REG
    mov r1, #0x01
    str r1, [r0]             // Bandera = 1

    b bucle_principal

// =========================================================
// Rutina para Ordenar los Números
// =========================================================
ordenar_numeros:
    ldr r0, =BANDERA_REG
    ldr r1, [r0]
    cmp r1, #0
    beq bucle_principal      // Si la bandera es 0, no hacer nada

    ldr r4, =NUMEROS_SRAM    // Puntero base
    mov r5, #0

burbuja_bucle_exterior:
    mov r6, #0
    add r7, r4, #4

burbuja_bucle_interior:
    ldr r0, [r7, #-4]
    ldr r1, [r7]

    cmp r0, r1
    ble no_swap
    
    // Hacer swap
    str r1, [r7, #-4]
    str r0, [r7]

no_swap:
    add r6, r6, #1
    add r7, r7, #4
    cmp r6, #(TAMANO_BUFFER-1)
    bne burbuja_bucle_interior

    add r5, r5, #1
    cmp r5, #(TAMANO_BUFFER-1)
    bne burbuja_bucle_exterior

    // Ordenación completada: encender LED
    ldr r0, =GPIOA_ODR
    ldr r1, [r0]
    orr r1, r1, #0x00000001  // Encender LED (PA0)
    str r1, [r0]

    b bucle_principal

// =========================================================
// Rutina para Resetear
// =========================================================
reset_programa:
    ldr r0, =GPIOA_ODR
    ldr r1, [r0]
    bic r1, r1, #0x00000001  // Apagar LED (PA0)
    str r1, [r0]
    
    b main                   // Reiniciar el programa

.end