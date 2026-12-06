FROM debian:trixie
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      live-build debootstrap squashfs-tools xorriso mtools dosfstools cpio rsync \
      grub-common grub-pc-bin grub-efi-amd64-bin \
      syslinux syslinux-common syslinux-utils isolinux \
      debian-archive-keyring ca-certificates curl zstd xz-utils file apt-utils \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /work
