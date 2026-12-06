#!/usr/bin/env bash
# Uso: sudo ./scripts/write-usb.sh /dev/sdX [arquivo.iso]
# CUIDADO: apaga tudo do pendrive. Confira o dispositivo com lsblk antes.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Rode com sudo."; exit 1; }
DEV=${1:-}; cd "$(dirname "$(readlink -f "$0")")/.."
ISO=${2:-$(ls -1t out/*.iso | head -n1)}
[[ -b $DEV ]] || { echo "Uso: sudo $0 /dev/sdX [iso]"; lsblk -d -o NAME,SIZE,TRAN,MODEL; exit 1; }

TRAN=$(lsblk -dno TRAN "$DEV" | tr -d ' ')
[[ $TRAN == usb ]] || { echo "$DEV não é USB (TRAN='$TRAN'). Abortando por segurança."; exit 1; }
if lsblk -no MOUNTPOINTS "$DEV" | grep -qE '^/($|boot)'; then
  echo "$DEV contém o sistema atual. Abortando."; exit 1
fi

lsblk -o NAME,SIZE,MODEL,TRAN "$DEV"
read -rp "Apagar $DEV e gravar $(basename "$ISO")? Digite o caminho do dispositivo para confirmar: " C
[[ $C == "$DEV" ]] || { echo "Cancelado."; exit 1; }

umount "$DEV"?* 2>/dev/null || true
dd if="$ISO" of="$DEV" bs=4M conv=fsync status=progress
sync
echo "Pronto. Pode remover o pendrive."
