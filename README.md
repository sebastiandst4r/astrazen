# AstraZen Linux
CachyOS-based. **Beta: never booted or installed yet.** Test in a virtual machine (UEFI) first.

## Build in the cloud
Actions tab → **Build AstraZen ISO** → **Run workflow**. Download from **Releases**.
If the ISO is split: `cat astrazen-standard.iso.part* > astrazen-standard.iso`, then `sha256sum -c astrazen-standard.iso.sha256`.

## Build locally
    ./build-iso.sh standard    # x86-64-v3 CPUs (AVX2), includes NVIDIA
    ./build-iso.sh compat      # older CPUs, Celeron, Pentium

## Your files
- `airootfs/etc/skel/.config/` : your Hyprland + Serpantinum dotfiles. Must be `hyprland.lua` (Hyprland 0.57 dropped `.conf`).
- `profile/packages.extra` : packages your dotfiles need.
- `assets/logo.svg` or `logo.png` : logo.

## Fortnite
Not ready out of the box. After installing, follow https://wiki.cachyos.org/configuration/easy_anti_cheat/
(`sudo eac-setup`, then Secure Boot). If you dual-boot, have your BitLocker recovery key ready.
