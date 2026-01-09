# =================================================
# Repository root (relative to singles/)
# =================================================
REPO_ROOT := ..

include $(REPO_ROOT)/toolchain/Makefile.common

# =================================================
# Action targets (from original Makefile)
# =================================================
ACTIONS := all device fuse flash verify size clean rebuild upload qupload

# =================================================
# Resolve firmware name from command line
# =================================================
ifeq ($(TARGET),)
FIRMWARE := $(filter-out $(ACTIONS),$(MAKECMDGOALS))
ifneq ($(strip $(FIRMWARE)),)
TARGET := $(firstword $(FIRMWARE))
endif
endif

# =================================================
# Prevent firmware names from being treated as files
# =================================================
ifneq ($(TARGET),)
.PHONY: $(TARGET)
$(TARGET): ;
endif

SRC := $(TARGET).c

# =================================================
# Build outputs (GLOBAL build/)
# =================================================
BUILD := $(ROOT_BUILD)/singles
ELF   := $(BUILD)/$(TARGET).elf
HEX   := $(BUILD)/$(TARGET).hex

# =================================================
# Phony targets (ALL preserved)
# =================================================
.PHONY: all device fuse flash verify size clean rebuild upload qupload

# =================================================
# Guard
# =================================================
ifeq ($(TARGET),)
all:
	@echo "ERROR: Specify firmware name"
	@echo "Usage:"
	@echo "  make blink qupload"
	@echo "  make qupload blink"
	@echo "  make TARGET=blink upload"
else
all: $(HEX)
endif

# =================================================
# Build rules
# =================================================
$(BUILD):
	@mkdir -p $(BUILD)

$(ELF): $(SRC) | $(BUILD)
	@echo "-> Compiling $(SRC)"
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $<

$(HEX): $(ELF)
	@echo "-> Creating Intel HEX $@"
	$(OBJCOPY) -O ihex -R .eeprom $< $@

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
	@echo "==> Flashing $(HEX)"
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U flash:w:$<:i $(AVRDUDE_OPTS)

verify: $(HEX)
	@echo "==> Verifying flash"
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U flash:v:$<:i $(AVRDUDE_OPTS)

# =================================================
# Size
# =================================================
size: $(ELF)
	@$(SIZE) --format=avr --mcu=$(MCU) $(ELF)

# =================================================
# Cleanup
# =================================================
clean:
	@rm -rf $(BUILD)

rebuild: clean all

# =================================================
# Composite workflows (UNCHANGED semantics)
# =================================================
upload: all size device fuse flash verify
	@echo "==> Build and upload completed"

qupload: all flash verify
	@echo "==> Quick upload completed"
