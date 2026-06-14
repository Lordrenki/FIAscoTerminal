#!/usr/bin/env bash
set -euo pipefail
mkdir -p bin
nasm -f bin src/fiasco.asm -o bin/FIASCO.COM
wc -c bin/FIASCO.COM
