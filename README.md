# Zéfiro Linux

Distro leve baseada em Debian 13 (trixie) + Xfce/X11, feita para PC antigo (Pentium E5800, 6 GiB, GeForce 210).

## Requisitos para buildar
- ~15 GB livres em disco, internet, e `sudo apt install docker.io qemu-system-x86 qemu-utils ovmf`

## Passos
1. `./build.sh`                       -> gera `out/zefiro-AAAAMMDD-amd64.iso`
2. `./scripts/test-qemu.sh uefi live` -> testa o live em UEFI (`bios` para modo legado)
3. `./scripts/test-qemu.sh uefi install` e depois `... uefi disk` -> testa instalar e bootar
4. `lsblk` para achar o pendrive, depois `sudo ./scripts/write-usb.sh /dev/sdX`

## Mudar nome / pacotes
- Nome: `livebuild/auto/config` (iso-*), hook `0100-zefiro.hook.chroot`
- Pacotes: `livebuild/config/package-lists/zefiro.list.chroot`
- Ajustes de sistema: `livebuild/config/includes.chroot/etc/...`
