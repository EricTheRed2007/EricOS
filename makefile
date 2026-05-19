SHELL := powershell.exe
.SHELLFLAGS := -NoProfile -Command

.PHONY: all build run

# Clean target removed from the default chain since files auto-overwrite
all: build run

build:
	@Write-Host "--- Starting OS Build Process ---" -ForegroundColor Cyan
	
	nasm -f bin boot/MBR.asm -o build/MBR.bin
	
	del build/disk.img -ErrorAction Ignore
	fsutil file createnew build/disk.img 33554432
	
	dd --% if=build/MBR.bin of=build/disk.img conv=notrunc bs=512 count=1
	
	@Write-Host "--- Build Complete: build/disk.img is ready ---" -ForegroundColor Green

run:
	@Write-Host "--- Launching QEMU ---" -ForegroundColor Yellow
	qemu-system-x86_64 -drive format=raw,file=build/disk.img
