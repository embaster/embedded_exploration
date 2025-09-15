/**
 * @file main.s
 * @author Dariusz Kopka
 * @brief Bare-metal assembly program for the nRF52832 (Cortex-M4).
 * 
 * This program initializes the GPIO for pin P0.17 (connected to an LED)
 * and then enters an infinite loop to blink the LED on and off. It uses
 * a simple software delay loop for timing.
 * 
 * Target MCU: nRF52832
 * Toolchain: GNU Arm Embedded Toolchain
 */
.syntax unified
.cpu cortex-m4
.fpu softvfp
.thumb

default_handler:
    b default_handler

.section .isr_vector,"a",%progbits
.type g_isr_vector, %object
.size g_isr_vector, .-g_isr_vector

/* B1.5 Vector Table Definition */
/* https://developer.arm.com/documentation/ddi0403/ee */
g_isr_vector:
    .word _estack           /* Initial Stack Pointer (from linker script) */
    .word _reset_handler + 1 /* Reset Handler (+1 for Thumb state) */
    .word default_handler   /* NMI (Non-Maskable Interrupt) */
    .word default_handler   /* Hard Fault Handler */
    .word default_handler   /* Bus Fault Handler */
    .word default_handler   /* Usage Fault Handler */
    .rept 4                 /* Syntax to repeat next entry 4 times */
    .word 0                 /* Reserved */
    .endr
    .word default_handler   /* Supervisor Call Handler */
    .word default_handler   /* Debug Monitor Handler */
    .word 0                 /* Reserved */
    .word default_handler   /* PendSV Handler */
    .word default_handler   /* SysTick Handler */
    /* External interrupts */
    /* ... */

/* GPIO Registers Definition */
/* https://docs.nordicsemi.com/bundle/ps_nrf52832/page/gpio.html#d918e278 */
.equ GPIO_P0_BASE,          0x50000000  /* GPIO Port 0 Base Address */
.equ GPIO_OUT,              0x504       /* Read pin states */
.equ GPIO_OUTSET,           0x508       /* Set pins high */
.equ GPIO_OUTCLR,           0x50C       /* Set pins low */
.equ GPIO_DIRSET,           0x518       /* Set pin direction to output */

.equ LED1_PIN,              17
.equ LED1_MASK,             (1 << LED1_PIN)

.equ DELAY_COUNT,           3000000     /* Iterations for delay loop */

.section .text
.global _reset_handler

_reset_handler:
    ldr r0, =GPIO_P0_BASE       /* Load base address for GPIO Port 0 */
    ldr r1, =LED1_MASK          /* Load bitmask for our LED */
    /* Configure LED pin as output */
    str r1, [r0, #GPIO_DIRSET]  /* *(GPIO_P0_BASE + GPIO_DIRSET) = LED1_MASK */
    /* LED is ON now */

main_loop:
    ldr r2, [r0, #GPIO_OUT]     /* r2 = *(0x50000000 + GPIO_OUT) */
    tst r2, r1                  /* r2 & r1 => Set flags (Z if zero) */ 
    bne led_is_on               /* If Z is clear, branch to led_is_on */

led_is_off:
    str r1, [r0, #GPIO_OUTSET]  /* *(r0 + 0x508) = r1 // Set bit 17 in OUTSET register */
    b delay

led_is_on:
    str r1, [r0, #GPIO_OUTCLR]  /* *(r0 + 0x50C) = r1 // Clear bit 17 in OUTCLR register */

delay:
    ldr r3, =DELAY_COUNT        /* Load delay duration into counter register */
delay_loop:
    subs r3, r3, #1             /* Decrement counter */
    bne delay_loop              /* Loop until counter is zero */

    b main_loop                 /* Return to the main loop to repeat */
