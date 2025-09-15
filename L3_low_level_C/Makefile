# ====================================================================
# Project-specific Makefile for L2_low_level_C
# ====================================================================



# --- Project Specifics ---

# Final output binary name (without extension)
TARGET := nrf52832-blink

# Source files
C_SOURCES := $(wildcard *.c)


# Include the common target and rules files from the project root.
include ../Makefile.target
include ../Makefile.rules

# Linker script
LDSCRIPT := memory.ld

# Compiler flags
# Combines the MCU architecture flags with project-specific flags.
CFLAGS := $(MCU_ARCH_FLAGS) -g -nostdlib -fno-builtin

# Linker flags
LDFLAGS := -T$(LDSCRIPT) --gc-sections

# --- Build Rules ---

# List of object files to be created from C sources.
OBJECTS := $(patsubst %.c,$(BUILD_DIR)/%.o,$(C_SOURCES))

# Rule to compile a .c file into a .o file.
$(BUILD_DIR)/%.o: %.c | $(BUILD_DIR)
	@echo "  CC      $(notdir $@)"
	@$(CC) $(CFLAGS) -c $< -o $@

# Rule to link the final .elf file from the object files.
$(BUILD_DIR)/$(TARGET).elf: $(OBJECTS)
	@echo "  LD      $(notdir $@)"
	@$(LD) $(LDFLAGS) -o $@ $^