# =============================================================
# AVR Repository Root Makefile
# =============================================================
# This file exists ONLY to document and coordinate the repo.
# Actual builds happen inside individual project directories.
# =============================================================

.PHONY: help projects cleanAll createproject

help:
	@echo "============================================================"
	@echo " AVR Embedded Project Build System"
	@echo "============================================================"
	@echo
	@echo "This repository contains multiple AVR projects."
	@echo "Each project has its own Makefile and is built independently."
	@echo
	@echo "------------------------------------------------------------"
	@echo " Repository Structure"
	@echo "------------------------------------------------------------"
	@echo
	@echo "avr/"
	@echo "├── toolchain/"
	@echo "│   └── Makefile.common   Shared toolchain configuration"
	@echo "│"
	@echo "├── projects/"
	@echo "│   ├── <project>/"
	@echo "│   │   ├── src/          Project source files"
	@echo "│   │   ├── include/      Project headers"
	@echo "│   │   └── Makefile     Project build rules"
	@echo "│   └── ..."
	@echo "│"
	@echo "├── build/                Global build output directory"
	@echo "│   └── <project>/"
	@echo "│       ├── <project>.elf"
	@echo "│       └── <project>.hex"
	@echo
	@echo "------------------------------------------------------------"
	@echo " How to Build a Project"
	@echo "------------------------------------------------------------"
	@echo
	@echo "Enter a project directory:"
	@echo "  cd projects/<project>"
	@echo
	@echo "Then run:"
	@echo "  make            Build firmware (default)"
	@echo "  make clean      Remove build output"
	@echo "  make rebuild    Clean and rebuild"
	@echo "  make size       Show flash/RAM usage"
	@echo "  make flash      Flash firmware to MCU"
	@echo "  make verify     Verify flashed firmware"
	@echo "  make upload     Full build + flash workflow"
	@echo "  make qupload    Fast build + flash"
	@echo
	@echo "------------------------------------------------------------"
	@echo " Toolchain Configuration (Shared)"
	@echo "------------------------------------------------------------"
	@echo
	@echo "All toolchain settings are defined in:"
	@echo "  toolchain/Makefile.common"
	@echo
	@echo "Including:"
	@echo "  MCU      = $(MCU)"
	@echo "  F_CPU    = $(F_CPU)"
	@echo "  CC       = $(CC)"
	@echo "  PROG     = $(PROG)"
	@echo "  PART     = $(PART)"
	@echo
	@echo "Do NOT edit these in project Makefiles."
	@echo
	@echo "------------------------------------------------------------"
	@echo " IntelliSense / Editor Support"
	@echo "------------------------------------------------------------"
	@echo
	@echo "clangd is used for accurate AVR diagnostics."
	@echo
	@echo "To enable IntelliSense:"
	@echo "  1. Install clangd"
	@echo "  2. cd projects/<project>"
	@echo "  3. bear -- make"
	@echo
	@echo "compile_commands.json is generated automatically"
	@echo "and is not tracked in git."
	@echo
	@echo "------------------------------------------------------------"
	@echo " Notes"
	@echo "------------------------------------------------------------"
	@echo
	@echo "- HEX is the primary flashable output."
	@echo "- ELF is an intermediate artifact."
	@echo "- Fuse writing is intentionally not supported."
	@echo "- All build outputs are reproducible and ignored by git."
	@echo
	@echo "============================================================"
	@echo " for serial moniter use : minicom -D /dev/ttyUSB0 -b 9600"

projects:
	@ls projects

cleanAll:
	@echo "==> Removing all build artifacts"
	@rm -rf ../build
	@echo "==> Done"



createproject:
	@read -p "Project name: " NAME; \
	if [ -z "$$NAME" ]; then \
		echo "Error: project name cannot be empty"; exit 1; \
	fi; \
	if [ -d projects/$$NAME ]; then \
		echo "Error: project '$$NAME' already exists"; exit 1; \
	fi; \
	echo "==> Creating project '$$NAME'"; \
	mkdir -p projects/$$NAME/src projects/$$NAME/include; \
	sed "s/@PROJECT@/$$NAME/g" \
		toolchain/templates/Makefile.project.in \
		> projects/$$NAME/Makefile; \
	sed "s/@PROJECT@/$$NAME/g" \
		toolchain/templates/main.c.in \
		> projects/$$NAME/src/main.c; \
	echo "==> Project '$$NAME' created successfully"; \
	echo; \
	if command -v bear >/dev/null 2>&1; then \
		echo "==> Generating compile_commands.json (bear detected)"; \
		(cd projects/$$NAME && bear -- make); \
	else \
		echo "==> Warning: 'bear' not installed; skipping compile_commands.json generation"; \
		echo "    Install with: sudo apt install bear"; \
	fi
