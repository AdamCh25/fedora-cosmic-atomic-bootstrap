#!/bin/bash
# Agro-Pustelnik COSMIC Bootstrap v1.0

echo "🚀 Mac mini 2013/2018 Setup"

# 1. T2/SWAY REBASE (zamiast COSMIC/GNOME)
if lspci | grep -qi apple.*t2; then
  echo "✅ T2 Mac 2018 → t2-atomic-sway..."
  # Krok 1: unsigned interim (jak w instrukcji)
  rpm-ostree rebase ostree-unverified-registry:ghcr.io/lauretano/t2-atomic-sway:latest
  # Krok 2: signed final (po restarcie, ale tu upraszczamy)
  echo "Po restarcie: rpm-ostree rebase ostree-image-signed:docker://ghcr.io/lauretano/t2-atomic-sway:latest"
else
  echo "✅ Mac mini 2013/PC → Sway Atomic..."
  rpm-ostree rebase fedora:fedora/43/x86_64/sway
fi
systemctl reboot

# 2. FLATPAK GUI (po rebase)
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub com.vivaldi.Vivaldi org.telegram.desktop com.gigitux.youp org.Videolan.VLC org.keepassxc.KeePassXC com.brave.Browser md.obsidian.Obsidian com.visualstudio.code

# 3. TOOLBOX CLI
toolbox create -i fedora:43 dev-homelab
toolbox enter dev-homelab -- bash -c "
  sudo dnf install -y btop fastfetch htop git vim tmux podman-compose
  echo 'fastfetch' >> ~/.bashrc
"

echo "✅ toolbox run btop | toolbox run fastfetch"

echo "🔄 Syncthing toolbox"
toolbox create dev-homelab 2>/dev/null || true
toolbox enter dev-homelab -- bash -c "
  sudo dnf install -y syncthing
  mkdir -p /var/home/Adam/Sync/.stfolder
  echo '.DS_Store' > /var/home/Adam/Sync/.stignore
  systemctl --user enable --now syncthing
"
echo "✅ Syncthing: localhost:8384"


echo "🚀 Instaluję Alacritty (szybki terminal)..."
sudo rpm-ostree install alacritty
# Lub z Copr dla nowszej wersji: sudo dnf copr enable pschyska/alacritty && sudo rpm-ostree install alacritty

echo "✅ Alacritty gotowy po restarcie. Uruchom: alacritty"
