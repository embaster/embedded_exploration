/* This is the C equivalent of a minimal bare-metal linker script. */
/* It defines the memory layout for a Cortex-M microcontroller. */

ENTRY(reset_handler);

/* Define the memory regions of our target device.
   FLASH is read-only and contains our program code.
   RAM is read-write and is used for data and the stack. */
MEMORY
{
  FLASH : ORIGIN = 0x00000000, LENGTH = 128K
  RAM   : ORIGIN = 0x20000000, LENGTH = 32K
}

/* Define the program headers. These describe the loadable segments
   of the program, telling the OS/loader how to map the file into memory. */
PHDRS
{
    flash_segment PT_LOAD FLAGS(5); /* R+X = 5 */
    ram_segment PT_LOAD FLAGS(6);   /* R+W = 6 */
}

SECTIONS
{
    .isr_vector :
    {
        . = ALIGN(4);
        KEEP(*(.isr_vector));
        . = ALIGN(4);
    } > FLASH :flash_segment

    .text :
    {
        . = ALIGN(4);
        /* The KEEP command ensures the reset_handler section is not discarded. */
        KEEP(*(.text.reset_handler));
        *(.text)
        *(.text*)
        *(.rodata)
        *(.rodata*)
        . = ALIGN(4);
    } > FLASH :flash_segment

    /* The .data section contains initialized data (e.g., global variables). */
    .data :
    {
        . = ALIGN(4);
        _sdata = .;
        *(.data)
        *(.data*)
        . = ALIGN(4);
        _edata = .;
    } > RAM AT > FLASH :ram_segment

    _sidata = LOADADDR(.data);
 
    /* The .bss section contains uninitialized data. */
    .bss :
    {
        . = ALIGN(4);
        _sbss = .;
        *(.bss)
        *(.bss*)
        *(COMMON)
        . = ALIGN(4);
        _ebss = .;
    } > RAM :ram_segment

    /* Stack pointer location */
    _estack = ORIGIN(RAM) + LENGTH(RAM);
    
    /DISCARD/ :
    {
        *(.comment);
    }
}
