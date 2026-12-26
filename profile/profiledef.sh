#!/usr/bin/env bash
# shellcheck disable=SC2034
iso_name="astrazen"
iso_label="ASTRAZEN_$(date +%Y%m)"
iso_publisher="sebastiandst4r <https://github.com/sebastiandst4r>"
iso_application="AstraZen Linux Live"
iso_version="$(date +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=('bios.syslinux' 'uefi.grub')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '19' '-b' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/etc/sudoers.d/10-astrazen-live"]="0:0:440"
  ["/etc/polkit-1/rules.d"]="0:0:750"
  ["/usr/local/bin/astrazen-session"]="0:0:755"
  ["/usr/local/bin/astrazen-disk"]="0:0:755"
  ["/usr/local/bin/astrazen-unlive"]="0:0:755"
  ["/usr/local/bin/astrazen-finalize"]="0:0:755"
  ["/usr/local/bin/astrazen-bootmenu"]="0:0:755"
  ["/etc/skel/.config/hypr/astrazen-auto-tune.sh"]="0:0:755"
)
