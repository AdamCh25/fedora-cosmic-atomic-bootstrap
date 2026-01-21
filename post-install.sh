#!/bin/bash
# post-sway-install.sh: Po rebase (GUI + toolbox)

echo "🔄 Instalacja po Sway rebase..."

# Layering GUI
sudo rpm-ostree install alacritty waybar wofi redshift

# Toolbox
toolbox create --image fedora-toolbox:43 dev-homelab
toolbox run -c dev-homelab sudo dnf install btop fastfetch syncthing

# Aliasy + redshift
cat >> ~/.bashrc << EOF
alias bt='toolbox run -c dev-homelab btop'
alias ff='toolbox run -c dev-homelab fastfetch'
alias st='toolbox run -c dev-homelab systemctl --user status syncthing'
EOF
source ~/.bashrc
redshift -PO 4500

echo "✅ Gotowe po reboot! alacritty / bt / ff"
