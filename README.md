# AVR Embedded Project Build System

This repository contains multiple AVR projects. Each project has its own Makefile and is built independently.

## Repository Structure

```
avr/
├── toolchain/                         Shared build system & templates
│   ├── Makefile.common                Toolchain configuration
│   └── templates/                     Project templates
│       ├── main.c.in
│       └── Makefile.project.in
│
├── common/                            Shared utilities
│   ├── include/                       Shared headers (USART.h, etc.)
│   └── src/                           Shared source files
│
├── projects/                          Main project directory
│   ├── blink/                         Simple LED blink
│   ├── serialloopback/                Serial communication demo
│   ├── i2c_scanner/                   I2C device scanner
│   ├── cache/                         Experimental/sandbox projects
│   └── ...
│
├── singles/                           Single-file standalone projects
│   └── Makefile
│
├── build/                             Global build output (generated)
│   ├── blink/
│   └── ...
│
├── Makefile                           Root makefile
└── README.md                          This file
```

## Creating a New Project

Use the template system to quickly scaffold a new project:

```bash
make createproject
```

This command will:
1. Prompt you for a project name
2. Create the project directory structure under `projects/<name>/`
3. Generate a `Makefile` from the template
4. Generate `src/main.c` from the template
5. Automatically generate `compile_commands.json` if `bear` is installed

The new project will be immediately ready to build.

## How to Build a Project

### Enter a project directory:
```bash
cd projects/<project>
```

### Then run:

| Command | Description |
|---------|-------------|
| `make` | Build firmware (default) |
| `make clean` | Remove build output |
| `make rebuild` | Clean and rebuild |
| `make size` | Show flash/RAM usage |
| `make flash` | Flash firmware to MCU |
| `make verify` | Verify flashed firmware |
| `make upload` | Full build + flash workflow |
| `make qupload` | Fast build + flash |
| `make device` | Show connected AVR devices |
| `make fuse` | Read fuse settings |
| `make disasm` | Generate disassembly listing |
| `make debug` | Display build configuration |

## Project Configuration

Each project Makefile includes configurable options at the top:

### BAUD Rate
```makefile
BAUD := 9600
# common baudrates: 9600 19200 38400 57600 115200 250000 500000 1000000
```

### Library Mode (local vs global)
```makefile
LIB_MODE ?= global
```

- **`LIB_MODE=global`** (default): Uses shared USART library from `common/src/USART.c`
- **`LIB_MODE=local`**: Uses project-local USART implementation

Override at build time:
```bash
make LIB_MODE=local
```

### Custom Source Files

The Makefile automatically includes:
- All `.c` files in `src/`
- Based on `LIB_MODE`, either local or global USART library
- All headers in `include/`

Add new source files to `src/` and they'll be compiled automatically.

## Toolchain Configuration (Shared)

All toolchain settings are defined in `toolchain/Makefile.common`.

Configuration includes:
- **MCU** - Microcontroller unit
- **F_CPU** - CPU frequency
- **CC** - C compiler
- **PROG** - Programmer tool
- **PART** - Device part number

⚠️ **Do NOT edit these in project Makefiles.**

## IntelliSense / Editor Support

**clangd** is used for accurate AVR diagnostics.

### To enable IntelliSense:
1. Install clangd
2. Navigate to project directory: `cd projects/<project>`
3. Generate compile database: `bear -- make`

The `compile_commands.json` file is generated automatically and is not tracked in git.

## Notes

- **HEX** is the primary flashable output
- **ELF** is an intermediate artifact
- Fuse writing is intentionally not supported
- All build outputs are reproducible and ignored by git

## Serial Monitor

To connect to the serial monitor:
```bash
minicom -D /dev/ttyUSB0 -b 9600
```
