#!/usr/bin/env bash
# One-time Pi hardening and setup for the portfolio lab subdomain.
#
# REVIEW LAN_SUBNET BELOW BEFORE RUNNING.
# A wrong subnet will lock you out of SSH if you run this remotely.
#
# Safety: paste your dev machine's ~/.ssh/id_ed25519.pub into
# the Pi's ~/.ssh/authorized_keys BEFORE running this script,
# and keep the current SSH session open as a fallback while you
# open a second session to verify key-based auth works.

set -euo pipefail

# ============ EDIT THESE ============
LAN_SUBNET="192.168.1.0/24"      # your home LAN. Check with:  ip -4 addr
HOSTNAME="portfolio-pi"
# ====================================

if [[ $EUID -eq 0 ]]; then
   echo "run as a regular user (sudo is invoked per-command)" >&2
   exit 1
fi

if [[ ! -f "$HOME/.ssh/authorized_keys" ]]; then
    echo "error: ~/.ssh/authorized_keys not found." >&2
    echo "       add your dev machine's public key before running this script." >&2
    exit 1
fi

echo "[1/6] system update"
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git rsync ufw avahi-daemon \
    debian-keyring debian-archive-keyring apt-transport-https

echo "[2/6] SSH hardening"
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sudo sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sudo sed -i 's/^#*PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sudo sed -i 's/^#*ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config
sudo systemctl restart ssh
echo "    sshd hardened. backup saved at /etc/ssh/sshd_config.bak"

echo "[3/6] firewall — SSH only from ${LAN_SUBNET}"
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from "${LAN_SUBNET}" to any port 22 proto tcp comment 'SSH LAN only'
sudo ufw allow 8080/tcp comment 'Caddy local (behind cloudflared)'
sudo ufw --force enable
sudo ufw status verbose

echo "[4/6] hostname and mDNS"
sudo hostnamectl set-hostname "${HOSTNAME}"
sudo systemctl enable --now avahi-daemon
echo "    Pi reachable as ${HOSTNAME}.local on the LAN"

echo "[5/6] install Caddy"
if ! command -v caddy >/dev/null 2>&1; then
    curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' \
      | sudo gpg --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/caddy-stable-archive-keyring.gpg] https://dl.cloudsmith.io/public/caddy/stable/deb/debian any-version main" \
      | sudo tee /etc/apt/sources.list.d/caddy-stable.list > /dev/null
    sudo apt update && sudo apt install -y caddy
fi

# install the shipped Caddyfile if present next to this script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [[ -f "${SCRIPT_DIR}/Caddyfile" ]]; then
    sudo cp "${SCRIPT_DIR}/Caddyfile" /etc/caddy/Caddyfile
    sudo systemctl reload caddy
    echo "    Caddyfile installed and reloaded"
fi

echo "[6/6] web root"
sudo mkdir -p /var/www/lab
sudo chown "$USER:$USER" /var/www/lab
echo "    /var/www/lab ready (owned by $USER)"

cat <<'EOF'

===========================================
done. next steps (manual, interactive auth):
===========================================

1. install cloudflared:
   curl -L --output cloudflared.deb \
     https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-arm64.deb
   sudo dpkg -i cloudflared.deb

2. authenticate (browser opens on your dev machine):
   cloudflared tunnel login

3. create the tunnel:
   cloudflared tunnel create portfolio-lab

4. route DNS (your domain must be on Cloudflare):
   cloudflared tunnel route dns portfolio-lab lab.<yourdomain>

5. edit ~/.cloudflared/config.yml (see docs/deployment.md in the spec)

6. install as a service:
   sudo cloudflared service install
   sudo systemctl start cloudflared
   sudo systemctl enable cloudflared

7. from your dev machine on the LAN:
   ./scripts/deploy-lab.sh

EOF
