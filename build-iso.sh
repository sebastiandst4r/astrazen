#!/usr/bin/env bash
# Usage: ./build-iso.sh standard|compat
#   On CachyOS: builds natively. Anywhere else with Docker: builds in an Arch container.
#   STAGE_ONLY=1 assembles build/profile without building.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
TARGET="${1:-standard}"
[[ $TARGET == standard || $TARGET == compat ]] || { echo "Usage: $0 standard|compat" >&2; exit 1; }
LIVE_ISO_REF=8881bd4bea1f00efdfc27152e2ad44307de808df   # CachyOS-Live-ISO commit (boot menu files)
NEUTRALINO_VERSION=6.8.0
CACHY_KEY=F3B607488DB35A47

if [[ -z ${STAGE_ONLY:-} ]]; then
  if [[ -z ${ASTRAZEN_CONTAINER:-} ]] && ! grep -qs '^ID=cachyos' /etc/os-release; then
    command -v docker >/dev/null || { echo "Use CachyOS, or install Docker." >&2; exit 1; }
    exec sudo docker run --rm --privileged -e ASTRAZEN_CONTAINER=1 -v "$PWD:/repo" -w /repo \
      archlinux:latest bash ./build-iso.sh "$TARGET"
  fi
  [[ $EUID -eq 0 ]] || exec sudo --preserve-env=ASTRAZEN_CONTAINER "$0" "$TARGET"
  if [[ -n ${ASTRAZEN_CONTAINER:-} ]]; then
    sed -i 's/^#\?DisableSandbox.*//; s/^\[options\]/[options]\nDisableSandbox/' /etc/pacman.conf
    pacman-key --init
    pacman-key --populate archlinux
    pacman -Syu --noconfirm --needed archiso git curl jq unzip imagemagick librsvg
    pacman-key --recv-keys "$CACHY_KEY" --keyserver keyserver.ubuntu.com
    pacman-key --lsign-key "$CACHY_KEY"
  else
    pacman -S --noconfirm --needed archiso git curl jq unzip imagemagick librsvg
  fi
fi

WORK=$(mktemp -d /var/tmp/astrazen.XXXXXX)   # outside the mounted repo: faster, keeps permissions
trap 'rm -rf --one-file-system "$WORK" 2>/dev/null || true' EXIT
P=$WORK/profile; R=$P/airootfs
mkdir -p "$P" out

# ---- profile skeleton ----
cp -a airootfs "$R"
cp profile/profiledef.sh profile/pacman-$TARGET.conf "$P/"
mv "$P/pacman-$TARGET.conf" "$P/pacman.conf"
cp -r profile/grub "$P/grub"
git clone -q "${LIVE_ISO_REPO:-https://github.com/CachyOS/CachyOS-Live-ISO.git}" "$WORK/cachy"
git -C "$WORK/cachy" checkout -q "$LIVE_ISO_REF"
cp -r "$WORK/cachy/archiso/syslinux" "$P/syslinux"
sed -i 's/linux-cachyos-lts/linux-cachyos/g; s/CachyOS/AstraZen/g' "$P"/syslinux/*.cfg

# ---- packages (packages.extra is yours to edit) ----
lists=(profile/packages.common profile/packages.extra)
[[ $TARGET == standard ]] && lists+=(profile/packages.nvidia)
sed 's/#.*//' "${lists[@]}" | awk 'NF{print $1}' | sort -u > "$P/packages.x86_64"

# ---- pacman.conf for the installed system ----
{
  printf '[options]\nHoldPkg = pacman glibc\nColor\nParallelDownloads = 5\nSigLevel = Required DatabaseOptional\nLocalFileSigLevel = Optional\n'
  if [[ $TARGET == standard ]]; then
    echo 'Architecture = x86_64 x86_64_v3'
    for r in cachyos-v3 cachyos-core-v3 cachyos-extra-v3; do printf '\n[%s]\nInclude = /etc/pacman.d/cachyos-v3-mirrorlist\n' "$r"; done
  else
    echo 'Architecture = x86_64'
  fi
  printf '\n[cachyos]\nInclude = /etc/pacman.d/cachyos-mirrorlist\n'
  for r in core extra multilib; do printf '\n[%s]\nInclude = /etc/pacman.d/mirrorlist\n' "$r"; done
} > "$R/etc/pacman.conf"

# ---- live system plumbing ----
mkdir -p "$R"/etc/pacman.d/hooks "$R"/etc/systemd/system/multi-user.target.wants
cp "$WORK"/cachy/archiso/airootfs/etc/pacman.d/hooks/{uncomment-mirrors,zzzz99-remove-custom-hooks-from-airootfs}.hook "$R/etc/pacman.d/hooks/"
cp "$WORK"/cachy/archiso/airootfs/etc/systemd/system/{pacman-init.service,etc-pacman.d-gnupg.mount} "$R/etc/systemd/system/"
ln -sf ../pacman-init.service "$R/etc/systemd/system/multi-user.target.wants/pacman-init.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$R/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/sddm.service "$R/etc/systemd/system/display-manager.service"
ln -sf /usr/lib/systemd/system/graphical.target "$R/etc/systemd/system/default.target"

# ---- your dotfiles: keep them, only add our one-line hook ----
H=$R/etc/skel/.config/hypr
[[ -f $H/hyprland.lua ]] || cp profile/hyprland.default.lua "$H/hyprland.lua"
grep -q 'require("astrazen")' "$H/hyprland.lua" || printf '\nrequire("astrazen")\n' >> "$H/hyprland.lua"
chmod +x "$H/astrazen-auto-tune.sh"

# ---- logo and splash art (assets/logo.svg wins over logo.png) ----
S=$R/usr/share/astrazen; T=$R/usr/share/sddm/themes/astrazen
if [[ -f assets/logo.svg ]]; then rsvg-convert -w 512 -h 512 -a assets/logo.svg -o "$S/logo.png"
else magick assets/logo.png -resize 512x512 "$S/logo.png"; fi
cp "$S/logo.png" "$T/logo.png"
splash() { # width height output
  magick -size "$1x$2" -define gradient:angle=135 gradient:'#2e1065-#0e7490' \
    \( "$S/logo.png" -resize "x$(($2/4))" \) -gravity north -geometry "+0+$(($2/12))" -composite "PNG24:$3"
}
splash 1920 1080 "$S/limine-splash.png"
splash 1024 768  "$P/grub/splash.png"
splash 640 480   "$P/syslinux/splash.png"

# ---- "Is this a dual-boot?" launcher ----
APP=$R/usr/share/astrazen/installer
cp -r installer/app "$APP"
mkdir -p "$R/usr/share/astrazen/calamares"
cp -r installer/calamares/. "$R/usr/share/astrazen/calamares/"
if [[ -z ${STAGE_ONLY:-} ]]; then
  curl -fsSL -o "$WORK/neu.zip" \
    "https://github.com/neutralinojs/neutralinojs/releases/download/v$NEUTRALINO_VERSION/neutralinojs-v$NEUTRALINO_VERSION.zip"
  unzip -p "$WORK/neu.zip" neutralino-linux_x64 > "$APP/neutralino"
  meta=$(curl -fsSL "https://registry.npmjs.org/@neutralinojs/lib/$NEUTRALINO_VERSION" ||
         curl -fsSL https://registry.npmjs.org/@neutralinojs/lib/latest)
  curl -fsSL "$(jq -r .dist.tarball <<<"$meta")" | tar -xzO package/dist/neutralino.js > "$APP/resources/js/neutralino.js"
  [[ -s $APP/neutralino && -s $APP/resources/js/neutralino.js ]]
  chmod 755 "$APP/neutralino"
else
  echo '(stage only: Neutralino not downloaded)'
fi

if [[ -n ${STAGE_ONLY:-} ]]; then
  rm -rf build; mkdir build; cp -a "$P" build/profile; echo "Staged in build/profile"; exit 0
fi

# ---- build ----
name=astrazen-standard; [[ $TARGET == compat ]] && name=astrazen-compat-x86_64
rm -f out/"$name".*
mkarchiso -v -r -w "$WORK/work" -o "$WORK/iso" "$P"
iso=out/$name.iso
mv "$WORK"/iso/*.iso "$iso"
size=$(stat -c %s "$iso")
echo "ISO size: $size bytes"
(( size < 3000000000 )) || { echo "ERROR: over the 3 GB limit. Trim profile/packages.*" >&2; exit 1; }
(cd out && sha256sum "$name.iso" > "$name.iso.sha256")
# GitHub release files must be under 2 GiB
if [[ -n ${ASTRAZEN_CONTAINER:-} ]] && (( size >= 2000000000 )); then
  split -b 1900M -d "$iso" "$iso.part" && rm "$iso"
fi
chmod -R a+rwX out
