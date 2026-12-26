# Beginner safety guard for `su` (bash and zsh)
su() {
  local msg="If you don't know what root is for computers, close the app now"
  if [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] && command -v zenity >/dev/null 2>&1; then
    zenity --question --title="AstraZen" --text="$msg" --ok-label="I know, continue" --cancel-label="Close" 2>/dev/null || return 1
  elif [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] && command -v kdialog >/dev/null 2>&1; then
    kdialog --title AstraZen --warningcontinuecancel "$msg" || return 1
  else
    printf '%s\nPress Enter to continue or Ctrl+C to stop. ' "$msg" >&2
    read -r _ || return 1
  fi
  command su "$@"
}
