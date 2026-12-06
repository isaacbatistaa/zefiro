#!/usr/bin/env bash
# Roda DENTRO do container (ou direto num Debian 13). Não precisa chamar à mão.
set -euo pipefail
ROOT="$(dirname "$(dirname "$(readlink -f "$0")")")"
BUILD=/build
OUT="$ROOT/out"
mkdir -p "$OUT"

rm -rf "$BUILD"; mkdir -p "$BUILD"
cp -a "$ROOT/livebuild/." "$BUILD/"
cd "$BUILD"
chmod +x auto/* config/hooks/normal/*.hook.chroot

lb clean --purge >/dev/null 2>&1 || true
lb config
lb build 2>&1 | tee "$OUT/build.log"

ISO="$(ls -1 "$BUILD"/*.iso | head -n1)"
FINAL="$OUT/zefiro-$(date +%Y%m%d)-amd64.iso"
cp "$ISO" "$FINAL"
( cd "$OUT" && sha256sum "$(basename "$FINAL")" > "$(basename "$FINAL").sha256" )
chown "${HOST_UID:-0}:${HOST_GID:-0}" "$OUT"/* 2>/dev/null || true
echo "ISO pronta: $FINAL"
