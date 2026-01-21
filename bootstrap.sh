#!/bin/bash
# Agro-Pustelnik COSMIC Bootstrap v1.0

echo "🚀 Mac mini 2013/2018 Setup"

# 1. T2/COSMIC REBASE
if lspci | grep -qi apple.*t2; then
echo "T2 Mac 2018..."
rpm-ostree rebase ghcr.io/lauretano/t2-atomic-gnome:latest && systemctl reboot
else
echo "Mac mini 2013/PC..."
rpm-ostree rebase quay.io/fedora-ostree-desktops/cosmic-atomic:43 && systemctl reboot
fi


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
