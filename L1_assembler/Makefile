# ====================================================================
# Project-specific Makefile for L1_assembler
# ====================================================================

# --- Project Specifics ---

# Final output binary name (without extension)
TARGET := main

# Source files
ASM_SOURCES := main.s

# Include the common target and rules files from the project root.
# The '..' navigates up one directory.
include ../Makefile.target
include ../Makefile.rules

# Linker script
LDSCRIPT := nrf52832.ld

# Assembler flags
# Combines the MCU architecture flags with project-specific flags.
ASFLAGS := $(MCU_ARCH_FLAGS) -mfpu=fpv4-sp-d16 -mfloat-abi=soft

# Linker flags
LDFLAGS := -T$(LDSCRIPT) --gc-sections

# --- Build Rules ---

# List of object files to be created from assembly sources.
OBJECTS := $(patsubst %.s,$(BUILD_DIR)/%.o,$(ASM_SOURCES))

# Rule to assemble a .s file into a .o file.
$(BUILD_DIR)/%.o: %.s | $(BUILD_DIR)
	@echo "  AS      $(notdir $@)"
	@$(AS) $(ASFLAGS) -o $@ $<

# Rule to link the final .elf file from the object files.
$(BUILD_DIR)/$(TARGET).elf: $(OBJECTS)
	@echo "  LD      $(notdir $@)"
	@$(LD) $(LDFLAGS) -o $@ $^
