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

log "Sprawdzam wymagane narzędzia"
require_cmd flatpak
require_cmd toolbox

log "Dodaję Flathub"
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

log "Instaluję aplikacje Flatpak"
for app in "${FLATPAKS[@]}"; do
  if flatpak info "$app" >/dev/null 2>&1; then
    echo "✅ $app już zainstalowany"
  else
    echo "📦 Instaluję $app"
    flatpak install -y flathub "$app"
  fi
done

log "Tworzę toolbox ${TOOLBOX_NAME}"
if [ -n "${FEDORA_VERSION}" ]; then
  toolbox create -c "$TOOLBOX_NAME" --image "fedora-toolbox:${FEDORA_VERSION}" 2>/dev/null || true
else
  toolbox create -c "$TOOLBOX_NAME" 2>/dev/null || true
fi

log "Instaluję pakiety CLI w toolbox"
toolbox run -c "$TOOLBOX_NAME" bash -lc "
  sudo dnf install -y ${CLI_PACKAGES[*]}
  grep -qxF 'fastfetch' ~/.bashrc || echo 'fastfetch' >> ~/.bashrc
"

log "Przygotowuję katalog Sync"
mkdir -p "${SYNC_DIR}/.stfolder"
printf '.DS_Store\n' > "${SYNC_DIR}/.stignore"

log "Instrukcja Syncthing"
echo "Aby uruchomić Syncthing w toolbox:"
echo "toolbox run -c ${TOOLBOX_NAME} systemctl --user enable --now syncthing.service"

echo
echo "✅ Gotowe"
echo "Flatpaki: flatpak list"
echo "Toolbox: toolbox enter -c ${TOOLBOX_NAME}"
echo "Syncthing UI: http://localhost:8384"
