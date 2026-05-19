## EricOS
---
# An ambitious attempt to follow in the footsteps of God's best programmer.

<img src="assets/Terry.jfif">

---

EricOS is an operating system (barely) built from the ground up that I eventually intend to boot from Bare-metal.

The project currently focuses on:
- custom bootloading
- protected mode transition
- low-level memory and CPU initialization
- eventually running a freestanding C kernel on real hardware

I also intend to document the entire development process so the repository can serve as a learning resource for others getting into systems programming and OS development.


---

# Development Environment

The project is currently developed on Windows using:

| Tool           | Purpose                              |
| -------------- | ------------------------------------ |
| GCC            | Compiling freestanding C kernel code |
| NASM           | Assembling x86 assembly source files |
| LD             | Linking kernel binaries              |
| QEMU           | Emulating x86 hardware safely        |
| DD for Windows | Writing raw disk images              |
| Git            | Version control                      |
| Make           | Build automation                     |

---

# Required Tools

## 1. NASM

NASM (Netwide Assembler) is used for all low-level assembly code.

Examples:

* MBR
* VBR
* Stage2 loader
* Protected mode transition code
* Kernel entry stubs

### Installation

Download:

[https://www.nasm.us/](https://www.nasm.us/)

---

## 2. GCC

GCC is used to compile the freestanding kernel written in C.

The kernel is compiled without the standard library.

Typical flags:

```bash
-ffreestanding
-nostdlib
-m32
```

### Windows Setup

Recommended:

* MinGW-w64
* MSYS2

---

## 3. LD (GNU Linker)

The linker combines object files into a final kernel binary.

A custom linker script controls:

* kernel load address
* section layout
* entry points
* memory alignment

Example:

```ld
ENTRY(start)

SECTIONS
{
    . = 1M;

    .text : {
        *(.text)
    }

    .data : {
        *(.data)
    }

    .bss : {
        *(.bss)
    }
}
```

---

## 4. QEMU

QEMU emulates a full x86 machine and allows testing the OS without risking real hardware.

This is where most development and debugging happens.

### Installation

Download:

[https://www.qemu.org/download/](https://www.qemu.org/download/)


### Running EricOS

```bash
qemu-system-x86_64 -drive format=raw,file=disk.img
```

Useful flags:

```bash
qemu-system-x86_64 \
-drive format=raw,file=disk.img 
```

---

## 5. DD for Windows

DD writes raw byte streams directly into disk images or USB drives.

This is useful for:

* writing boot sectors
* creating bootable images
* testing on real hardware later

### Installation

One option:

[http://www.chrysocome.net/dd](http://www.chrysocome.net/dd)

Example:

```bash
dd if=vbr.bin of=disk.img bs=512 seek=2048 conv=notrunc
```

Meaning:

| Argument     | Purpose                   |
| ------------ | ------------------------- |
| if           | input file                |
| of           | output file               |
| bs           | block size                |
| seek         | offset in blocks          |
| conv=notrunc | prevents truncating image |


---

# Build Workflow

The general workflow looks like this:

```text
Assembly Source
        ↓
NASM
        ↓
Boot Binaries
        ↓
Disk Image
        ↓
QEMU
        ↓
Testing & Debugging
```

Kernel flow:

```text
C Source
        ↓
GCC
        ↓
Object Files
        ↓
LD
        ↓
Kernel Binary
        ↓
Disk Image
```

---

# Example Build Commands

## Assemble Bootloader

```bash
nasm -f bin boot/vbr.asm -o build/vbr.bin
```


# Creating a Disk Image

## Create Blank Image

```bash
fsutil file createnew disk.img 1474560
```

This creates a 1.44MB floppy-sized raw image.

---

## Write Bootloader

```bash
dd if=build/vbr.bin of=disk.img conv=notrunc
```

---

# Running the OS

```bash
qemu-system-x86_64 -drive format=raw,file=disk.img
```

If successful, QEMU will boot directly into the custom bootloader.

---

# Real Hardware Goal

Eventually, the disk image can be written to a USB flash drive:

```bash
dd if=disk.img of=/dev/sdX bs=4M status=progress
```

Then booted on a real x86 machine using Legacy BIOS mode.




