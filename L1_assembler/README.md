# L1: Bare-Metal Assembly Blinky for nRF52832

This project is an educational example demonstrating a simple "blinky" program written entirely in ARM Thumb assembly for the Nordic nRF52832 microcontroller (Cortex-M4). 

Its primary goal is to illustrate the low-level operations that a C compiler would typically handle, providing a clear link between high-level C code and the underlying machine instructions.

## Project Overview

The program performs the following actions:
1.  **Vector Table Setup**: Defines the initial stack pointer and the reset handler address, which are essential for the MCU to start correctly.
2.  **GPIO Configuration**: Configures GPIO pin **P0.17** as an output. On many nRF52 development kits, this pin is connected to an onboard LED.
3.  **Main Loop**: Enters an infinite loop that repeatedly toggles the state of the LED.
4.  **Software Delay**: Implements a basic, cycle-wasting delay loop to control the blinking speed.

---

## From C to Assembly

This project serves as a practical answer to the question: "What does C code actually *do* at the hardware level?"

Consider the equivalent C code for this project:

```c
#include <stdint.h>

// nRF52832 GPIO Port 0 Register Base Address
#define GPIO_P0_BASE 0x50000000
// Register offsets
#define GPIO_DIRSET  0x518
#define GPIO_OUTSET  0x508
#define GPIO_OUTCLR  0x50C
#define GPIO_OUT     0x504

#define LED1_PIN 17

// Volatile pointers to GPIO registers
volatile uint32_t* p_dirset = (uint32_t*)(GPIO_P0_BASE + GPIO_DIRSET);
volatile uint32_t* p_outset = (uint32_t*)(GPIO_P0_BASE + GPIO_OUTSET);
volatile uint32_t* p_outclr = (uint32_t*)(GPIO_P0_BASE + GPIO_OUTCLR);
volatile uint32_t* p_out    = (uint32_t*)(GPIO_P0_BASE + GPIO_OUT);

// Simple software delay
void delay(uint32_t count) {
    for (volatile uint32_t i = 0; i < count; ++i) {
        // Do nothing
    }
}

int main(void) {
    // Configure LED1_PIN as an output
    *p_dirset = (1 << LED1_PIN);

    while (1) {
        // Is the LED currently on?
        if ((*p_out & (1 << LED1_PIN)) != 0) {
            // If yes, turn it off
            *p_outclr = (1 << LED1_PIN);
        } else {
            // If no, turn it on
            *p_outset = (1 << LED1_PIN);
        }
        delay(300000);
    }
    return 0; // Should never be reached
}
```

The `main.s` file in this project implements this exact logic using direct assembly instructions, demonstrating:
-   **Memory Access**: How `ldr` (Load) and `str` (Store) instructions are used to manipulate memory-mapped peripheral registers, equivalent to dereferencing pointers in C.
-   **Control Flow**: How conditional branch instructions (`tst`, `bne`) create `if/else` logic and `b` creates the `while(1)` loop.
-   **Constants and Variables**: How `.equ` directives and register usage replace C variables and `#define` macros.

---

## Requirements

### Hardware
*   An nRF52832-based development board (e.g., Nordic DK, Adafruit Feather, etc.).
*   An SWD debugger (e.g., J-Link, ST-Link). The `openocd-nrf52.cfg` is configured for a J-Link.

### Software
*   **GNU Arm Embedded Toolchain**: Provides the assembler, linker, and other binary utilities (`arm-none-eabi-*`).
*   **OpenOCD**: To flash the program onto the microcontroller.

---

## Build and Flash Instructions

1.  **Navigate to the Directory**:
    ```sh
    cd path/to/L1_assembler
    ```

2.  **Clean Previous Build (Optional)**:
    ```sh
    make clean
    ```

3.  **Compile the Code**:
    This will assemble `main.s` and link it using the `nrf52832.ld` script, creating the final `.elf` and `.hex` files in the `build/` directory.
    ```sh
    make
    ```

4.  **Flash the Program**:
    Connect your debugger to the nRF52832 board. The following command will use OpenOCD to flash the compiled program.
    ```sh
    make flash
    ```

You should see the LED connected to pin P0.17 start blinking.

### Additional Makefile Targets

-   `make size`: Shows the size of the different sections of the compiled program.
-   `make disasm`: Creates a disassembly file (`build/main.dis`) for inspection.
