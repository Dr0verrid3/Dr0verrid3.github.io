# Pi setup files

One-time setup for the Raspberry Pi 5 that hosts `lab.<domain>`.

## What's here

- `setup.sh` — hardens SSH, configures UFW firewall, installs Caddy and avahi, sets hostname
- `Caddyfile` — Caddy config for serving `/var/www/lab`
- `README.md` — this file

## How to use

1. Flash a fresh Raspberry Pi OS 64-bit. Boot, connect to your LAN, enable SSH.

2. On your dev machine, generate an SSH key if you don't have one:
   ```
   ssh-keygen -t ed25519 -C "dev@yourname"
   ```

3. Copy your public key to the Pi (while password auth is still on):
   ```
   ssh-copy-id pi@<pi-lan-ip>
   ```

4. Copy this folder to the Pi:
   ```
   scp -r pi/ pi@<pi-lan-ip>:~/portfolio-pi-setup/
   ```

5. SSH to the Pi, edit `setup.sh`, confirm `LAN_SUBNET` matches your network:
   ```
   ssh pi@<pi-lan-ip>
   cd ~/portfolio-pi-setup
   nano setup.sh      # verify LAN_SUBNET
   bash setup.sh
   ```

6. Follow the printed next-steps for Cloudflare Tunnel (interactive, can't be automated).

7. **Safety during setup**: keep your current SSH session open as a fallback. Open a second SSH session (`ssh pi@<pi-lan-ip>`) in another terminal to verify key-based auth works BEFORE closing the first one. If the firewall rules or sshd changes lock you out, the first session is your lifeline.

## What NOT to do

These are hard rules for this portfolio's threat model:

- **Don't open port 22 on your router.** Ever.
- **Don't expose SSH through Cloudflare Tunnel.** The tunnel is for web traffic only.
- **Don't store the Pi's SSH key as a GitHub Actions secret.** Pi deploys happen over LAN only.
- **Don't disable UFW** without replacing it with equivalent rules. Firewall off = Pi exposed to anything else on the LAN (guest wifi, IoT devices, compromised phones).

If any of those would unblock something, the right solution is WireGuard back into your LAN, not opening a port. See `docs/deployment.md`.

## Rolling back

- SSH config backup lives at `/etc/ssh/sshd_config.bak` after `setup.sh` runs. Restore with `sudo cp /etc/ssh/sshd_config.bak /etc/ssh/sshd_config && sudo systemctl restart ssh`.
- UFW: `sudo ufw disable` (temporary) or `sudo ufw reset` (removes all rules).
- Caddy: `sudo systemctl stop caddy && sudo systemctl disable caddy`.
