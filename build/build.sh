#!/bin/bash

# WinStrike OS - Скрипт сборки
# Требует: NASM (ассемблер), dd (утилита)

set -e

echo "🔨 WinStrike OS - Сборка..."

# Создание папок если их нет
mkdir -p ../output

# Ассемблирование загрузчика
echo "📦 Сборка загрузчика..."
nasm -f bin ../boot/bootloader.asm -o ../output/bootloader.bin

# Ассемблирование ядра
echo "📦 Сборка ядра..."
nasm -f bin ../kernel/kernel.asm -o ../output/kernel.bin

# Создание образа диска (1.44 МБ флоппи)
echo "💾 Создание образа диска..."

# Инициализация пустого образа
dd if=/dev/zero of=winstrike.bin bs=512 count=2880 2>/dev/null

# Запись загрузчика в первый сектор
dd if=../output/bootloader.bin of=winstrike.bin bs=512 count=1 conv=notrunc 2>/dev/null

# Запись ядра со второго сектора
dd if=../output/kernel.bin of=winstrike.bin bs=512 seek=1 conv=notrunc 2>/dev/null

echo "✅ Сборка завершена!"
echo "📁 Образ: winstrike.bin"
echo "🚀 Для запуска: qemu-system-i386 -fda winstrike.bin"
