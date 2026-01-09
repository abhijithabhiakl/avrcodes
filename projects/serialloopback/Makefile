# =================================================
# Project-specific firmware configuration
# =================================================
BAUD := 9600
# common baudrates: 9600 19200 38400 57600 115200 250000 500000 1000000

# =================================================
# Repository root (relative to projects/<name>/)
# =================================================
REPO_ROOT := ../..
include $(REPO_ROOT)/toolchain/Makefile.common

# =================================================
# Project identity
# =================================================
TARGET := $(notdir $(CURDIR))

# =================================================
# Library selection: local | global
# =================================================
LIB_MODE ?= global

# =================================================
# Source & include selection
# =================================================
SRC :=

ifeq ($(LIB_MODE),local)

# ---- Local (project-owned) USART ----
CPPFLAGS += -Iinclude
SRC      += $(wildcard src/*.c)

else ifeq ($(LIB_MODE),global)

# ---- Global (shared) USART ----
CPPFLAGS += -I$(REPO_ROOT)/common/include

# All project sources EXCEPT local USART.c
SRC += $(filter-out src/USART.c,$(wildcard src/*.c))

# Global USART implementation
SRC += $(REPO_ROOT)/common/src/USART.c

else
$(error LIB_MODE must be 'local' or 'global')
endif

# =================================================
# Build output
# =================================================
BUILD := $(ROOT_BUILD)/$(TARGET)

ELF := $(BUILD)/$(TARGET).elf
HEX := $(BUILD)/$(TARGET).hex
LST := $(BUILD)/$(TARGET).lst

# =================================================
# Object files (mirror source tree under build/)
# =================================================
OBJ := $(patsubst %.c,$(BUILD)/%.o,$(SRC))

# =================================================
# Phony targets
# =================================================
.PHONY: all clean rebuild size device fuse flash verify upload qupload debug disasm

# =================================================
# Default target
# =================================================
all: $(HEX)

# =================================================
# Compile C → object
# =================================================
$(BUILD)/%.o: %.c
	@mkdir -p $(dir $@)
	@echo "-> Compiling $<"
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $< -o $@

# =================================================
# Link ELF
# =================================================
$(ELF): $(OBJ)
	@echo "-> Linking $@"
	$(CC) $(LDFLAGS) -o $@ $^

# =================================================
# Create HEX
# =================================================
$(HEX): $(ELF)
	@echo "-> Creating Intel HEX $@"
	$(OBJCOPY) -O ihex -R .eeprom $< $@

# =================================================
# Disassembly (optional)
# =================================================
disasm: $(ELF)
	@echo "-> Generating disassembly $(LST)"
	$(OBJDUMP) -S $< > $(LST)

# =================================================
# Debug info (optional)
# =================================================
debug:
	@echo "TARGET   = $(TARGET)"
	@echo "LIB_MODE = $(LIB_MODE)"
	@echo "SRC      = $(SRC)"
	@echo "OBJ      = $(OBJ)"
	@echo "BUILD    = $(BUILD)"
	@echo "MCU      = $(MCU)"
	@echo "F_CPU    = $(F_CPU)"
	@echo "BAUD     = $(BAUD)"

# =================================================
# Device info
# =================================================
device:
	@echo "==> lsusb"
	@lsusb || true
	@echo
	@$(AVRDUDE) -c $(PROG) -p $(PART) -v $(AVRDUDE_OPTS)

# =================================================
# Fuse read (SAFE)
# =================================================
fuse:
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U lfuse:r:-:h $(AVRDUDE_OPTS)
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U hfuse:r:-:h $(AVRDUDE_OPTS)
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U efuse:r:-:h $(AVRDUDE_OPTS)

# =================================================
# Flash / verify
# =================================================
flash: $(HEX)
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U flash:w:$<:i $(AVRDUDE_OPTS)

verify: $(HEX)
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U flash:v:$<:i $(AVRDUDE_OPTS)

# =================================================
# Size
# =================================================
size: $(ELF)
	@$(SIZE) --format=avr --mcu=$(MCU) $<

# =================================================
# Cleanup
# =================================================
clean:
	@rm -rf $(BUILD)

rebuild: clean all

# =================================================
# Composite workflows
# =================================================
upload: all size device fuse flash verify
	@echo "==> Build and upload completed"

qupload: all flash verify
	@echo "==> Quick upload completed"
