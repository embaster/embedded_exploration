// ====================================================================
// This is a self-contained, minimal C file for the nRF52840.
// It assumes a linker script is in place to define memory regions.
// This file does NOT rely on a full SDK or header files.
// ====================================================================

#include <stdint.h>

// The Reset Handler, which serves as our program's entry point.
// We use the `naked` attribute to prevent the compiler from generating
// a standard function prologue/epilogue.
void reset_handler(void) __attribute__((naked, section(".text.reset_handler")));

// ====================================================================
// VECTOR TABLE
// The vector table must be at the very beginning of flash memory.
// It contains the initial stack pointer and the address of the
// Reset Handler, which the core jumps to on boot.
// ====================================================================
extern uint32_t _estack;

__attribute__((section(".isr_vector")))
const uint32_t *isr_vector[] = {
    (uint32_t *)&_estack,
    (uint32_t *)reset_handler
};

// ====================================================================
// Peripheral Register Definitions
// These are simplified register structs for the purpose of this example.
// ====================================================================

// Define the memory-mapped register addresses for GPIO port 0 (P0).
#define NRF_P0_BASE 0x50000000UL
#define NRF_P0 ((NRF_GPIO_Type *)NRF_P0_BASE)

// A simplified struct for the GPIO registers.
typedef struct {
    volatile uint8_t RESERVED0[0x504];
    volatile uint32_t OUT;
    volatile uint32_t OUTSET;
    volatile uint32_t OUTCLR;
    volatile uint32_t IN;
    volatile uint32_t DIR;
    volatile uint32_t DIRSET;
    volatile uint32_t DIRCLR;
    volatile uint32_t LATCH;
    volatile uint32_t DETECTMODE;
    volatile uint32_t RESERVED1[0x1d8];
    volatile uint32_t PIN_CNF[32];
} __attribute__((packed)) NRF_GPIO_Type;

// ====================================================================
// Application Logic
// ====================================================================

// Define a common LED pin number. P0.17 is a standard on many dev kits.
#define LED_PIN_NUMBER 17

// A simple busy-wait loop for a delay. This is inefficient but functional.
void _delay_ms(uint32_t ms) {
    // This value is a rough estimate for a 64 MHz clock.
    // It will not be accurate. A proper delay requires a timer peripheral.
    for (uint32_t i = 0; i < ms * 4000; i++) {
        __asm__("nop"); // Prevents the compiler from optimizing the loop away.
    }
}
void reset_handler(void) {
    // 1. Configure the pin as a general purpose output.
    // We are setting the `DIR` register bit.
    NRF_P0->DIRSET = (1UL << LED_PIN_NUMBER);

    // 2. Start the main program loop.
    for (;;) {
        // Toggle the LED on.
        NRF_P0->OUTCLR = (1UL << LED_PIN_NUMBER);
        _delay_ms(500);

        // Toggle the LED off.
        NRF_P0->OUTSET = (1UL << LED_PIN_NUMBER);
        _delay_ms(500);
    }
}

