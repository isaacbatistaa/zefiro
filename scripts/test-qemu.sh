#!/usr/bin/env bash
# Uso: ./scripts/test-qemu.sh <bios|uefi> <live|install|disk>
#   live    -> boota a ISO sem disco (só testar o sistema live)
#   install -> boota a ISO com um disco virtual de 20G (testar o instalador)
#   disk    -> boota o disco virtual já instalado (sem a ISO)
# Dependências: sudo apt install qemu-system-x86 qemu-utils ovmf
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
FW=${1:-bios}; WHAT=${2:-live}
ISO="$(ls -1t out/*.iso | head -n1)"
DISK="out/test-disk-$FW.qcow2"

ARGS=(-m 2048 -smp 2 -device virtio-vga -display gtk -nic user,model=virtio-net-pci -device intel-hda -device hda-duplex)
[[ -r /dev/kvm ]] && ARGS+=(-enable-kvm -cpu host) || echo "Aviso: sem KVM, vai ficar lento."

if [[ $FW == uefi ]]; then
  CODE=/usr/share/OVMF/OVMF_CODE_4M.fd; VARS=/usr/share/OVMF/OVMF_VARS_4M.fd
  [[ -f $CODE ]] || { echo "Instale: sudo apt install ovmf"; exit 1; }
  [[ -f out/OVMF_VARS.fd ]] || cp "$VARS" out/OVMF_VARS.fd
  ARGS+=(-drive if=pflash,format=raw,readonly=on,file="$CODE" -drive if=pflash,format=raw,file=out/OVMF_VARS.fd)
fi

case $WHAT in
  live)    ARGS+=(-cdrom "$ISO" -boot d) ;;
  install) [[ -f $DISK ]] || qemu-img create -f qcow2 "$DISK" 20G
           ARGS+=(-drive file="$DISK",if=virtio -cdrom "$ISO" -boot d) ;;
  disk)    ARGS+=(-drive file="$DISK",if=virtio) ;;
  *) echo "Modo inválido"; exit 1 ;;
esac
exec qemu-system-x86_64 "${ARGS[@]}"
