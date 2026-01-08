# =================================================
# Repository root (relative to projects/<name>/)
# =================================================
REPO_ROOT := ../..

include $(REPO_ROOT)/toolchain/Makefile.common

# =================================================
# Project identity
# =================================================
TARGET := timer_interrupt
SRC    := src/main.c

# =================================================
# Global build dir (ONE build/ at repo root)
# =================================================
BUILD := $(ROOT_BUILD)/$(TARGET)

ELF := $(BUILD)/$(TARGET).elf
HEX := $(BUILD)/$(TARGET).hex

# =================================================
# Phony targets (UNCHANGED)
# =================================================
.PHONY: all device fuse flash verify size clean rebuild upload qupload

# =================================================
# Default
# =================================================
all: $(HEX)

# =================================================
# Ensure build dir exists
# =================================================
$(BUILD):
	@mkdir -p $(BUILD)

# =================================================
# Build ELF
# =================================================
$(ELF): $(SRC) | $(BUILD)
	@echo "-> Compiling $@"
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $^

# =================================================
# HEX
# =================================================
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
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U flash:w:$<:i $(AVRDUDE_OPTS)

verify: $(HEX)
	@$(AVRDUDE) -c $(PROG) -p $(PART) -U flash:v:$<:i $(AVRDUDE_OPTS)

# =================================================
# Size
# =================================================
size: $(ELF)
	@$(SIZE) --format=avr --mcu=$(MCU) $<

# =================================================
# Cleanup (PROJECT ONLY)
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
