#!/usr/bin/env bash
set -euo pipefail

TOOLBOX_NAME="dev-homelab"
SYNC_DIR="${HOME}/Sync"
FEDORA_VERSION="$(rpm -E %fedora 2>/dev/null || true)"

FLATPAKS=(
  "com.vivaldi.Vivaldi"
  "org.telegram.desktop"
  "com.gigitux.youp"
  "org.videolan.VLC"
  "org.keepassxc.KeePassXC"
  "com.brave.Browser"
  "md.obsidian.Obsidian"
  "com.visualstudio.code"
)

CLI_PACKAGES=(
  btop
  fastfetch
  htop
  git
  vim
  tmux
  podman-compose
  syncthing
)

format_time() {
  local total="${1:-0}"
  local h=$((total / 3600))
  local m=$(((total % 3600) / 60))
  local s=$((total % 60))
  printf "%02d:%02d:%02d" "$h" "$m" "$s"
}

log() {
  echo
  echo "==> $1"
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "❌ Brak polecenia: $1"
    exit 1
  }
}

TOTAL_START=$(date +%s)

log "Sprawdzam wymagane narzędzia"
require_cmd flatpak
require_cmd toolbox

FLATHUB_START=$(date +%s)
log "Dodaję Flathub"
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
FLATHUB_END=$(date +%s)

FLATPAK_START=$(date +%s)
log "Instaluję aplikacje Flatpak"
FLATPAK_INSTALLED=0
FLATPAK_SKIPPED=0

for app in "${FLATPAKS[@]}"; do
  if flatpak info "$app" >/dev/null 2>&1; then
    echo "✅ $app już zainstalowany"
    ((FLATPAK_SKIPPED+=1))
  else
    echo "📦 Instaluję $app"
    flatpak install -y flathub "$app"
    ((FLATPAK_INSTALLED+=1))
  fi
done
FLATPAK_END=$(date +%s)

TOOLBOX_CREATE_START=$(date +%s)
log "Tworzę toolbox ${TOOLBOX_NAME}"
if toolbox list | awk '{print $1}' | grep -qx "$TOOLBOX_NAME"; then
  echo "✅ Toolbox ${TOOLBOX_NAME} już istnieje"
  TOOLBOX_CREATED="nie"
else
  if [ -n "${FEDORA_VERSION}" ]; then
    toolbox create -c "$TOOLBOX_NAME" --image "fedora-toolbox:${FEDORA_VERSION}"
  else
    toolbox create -c "$TOOLBOX_NAME"
  fi
  TOOLBOX_CREATED="tak"
fi
TOOLBOX_CREATE_END=$(date +%s)

TOOLBOX_PACKAGES_START=$(date +%s)
log "Instaluję pakiety CLI w toolbox"
toolbox run -c "$TOOLBOX_NAME" bash -lc "
  sudo dnf install -y ${CLI_PACKAGES[*]}
  grep -qxF 'fastfetch' ~/.bashrc || echo 'fastfetch' >> ~/.bashrc
"
TOOLBOX_PACKAGES_END=$(date +%s)

SYNC_START=$(date +%s)
log "Przygotowuję katalog Sync"
mkdir -p "${SYNC_DIR}/.stfolder"
printf '.DS_Store\n' > "${SYNC_DIR}/.stignore"
SYNC_END=$(date +%s)

TOTAL_END=$(date +%s)

FLATHUB_TIME=$((FLATHUB_END - FLATHUB_START))
FLATPAK_TIME=$((FLATPAK_END - FLATPAK_START))
TOOLBOX_CREATE_TIME=$((TOOLBOX_CREATE_END - TOOLBOX_CREATE_START))
TOOLBOX_PACKAGES_TIME=$((TOOLBOX_PACKAGES_END - TOOLBOX_PACKAGES_START))
SYNC_TIME=$((SYNC_END - SYNC_START))
TOTAL_TIME=$((TOTAL_END - TOTAL_START))

log "Instrukcja Syncthing"
echo "Aby uruchomić Syncthing w toolbox:"
echo "toolbox run -c ${TOOLBOX_NAME} systemctl --user enable --now syncthing.service"

echo
echo "==================== SUMMARY ===================="
echo "Flatpaków do sprawdzenia: ${#FLATPAKS[@]}"
echo "Flatpaki nowo zainstalowane: ${FLATPAK_INSTALLED}"
echo "Flatpaki pominięte: ${FLATPAK_SKIPPED}"
echo "Toolbox utworzony teraz: ${TOOLBOX_CREATED}"
echo "Pakiety CLI w toolbox: ${#CLI_PACKAGES[@]}"
echo
echo "Czas dodania Flathub:        $(format_time "$FLATHUB_TIME")"
echo "Czas instalacji Flatpaków:   $(format_time "$FLATPAK_TIME")"
echo "Czas tworzenia toolboxa:     $(format_time "$TOOLBOX_CREATE_TIME")"
echo "Czas instalacji CLI:         $(format_time "$TOOLBOX_PACKAGES_TIME")"
echo "Czas przygotowania Sync:     $(format_time "$SYNC_TIME")"
echo "Łączny czas wykonania:       $(format_time "$TOTAL_TIME")"
echo "================================================="
echo
echo "✅ Gotowe"
echo "Flatpaki: flatpak list"
echo "Toolbox: toolbox enter -c ${TOOLBOX_NAME}"
echo "Syncthing UI: http://localhost:8384"
