# Deployment

Two targets, two very different strategies:

- **Main portfolio** at `https://<username>.github.io` (or custom domain) — GitHub Pages, CI-driven, automatic on push to `main`.
- **Lab subdomain** at `https://lab.<domain>` — Raspberry Pi 5 + Caddy + Cloudflare Tunnel, deployed over the home LAN only, never through CI.

## Main portfolio — GitHub Pages

### Repo naming

Create the repo as `<your-github-username>.github.io` for root-domain hosting, or any other name for project-path hosting.

- Repo is `<username>.github.io` → no base path. `astro.config.mjs` needs `site: 'https://<username>.github.io'`.
- Repo is anything else (e.g. `portfolio`) → add `base: '/portfolio/'` to `astro.config.mjs` and reference it in all internal links via `import.meta.env.BASE_URL`.

### Custom domain

If using a custom domain:

1. Add a `CNAME` file in `public/` with the domain (e.g. `yourname.dev`).
2. GitHub repo settings → Pages → Custom domain → set and enforce HTTPS.
3. DNS: at your registrar, add:
   - `A` records for the apex pointing to GitHub Pages IPs (`185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`)
   - `CNAME` for `www` pointing to `<username>.github.io`

Astro config in this case:

```js
export default defineConfig({
  site: 'https://yourname.dev',
  // no base path needed
})
```

### GitHub Actions workflow

Lives at `.github/workflows/deploy.yml` in the spec package. Runs on push to `main`, builds, publishes to Pages.

### Repo settings

Settings → Pages → Build and deployment → Source: **GitHub Actions**.

### Branch protection

Settings → Branches → Branch protection rule for `main`:

- Require a pull request before merging
- Require status checks to pass before merging — select the `build` job from `deploy.yml`
- Require branches to be up to date before merging
- Do not allow bypassing the above settings
- Allow auto-merge (Settings → General → Pull Requests → Allow auto-merge)

With these rules in place, the Claude Code workflow is: open PR → auto-merge enabled → CI goes green → merged → deployed, all hands-off.

## Lab subdomain — Pi 5 + Caddy + Cloudflare Tunnel

The lab subdomain hosts self-run projects, dashboards, and anything you want to serve from hardware you control. This doc covers the static baseline. Dynamic apps run as separate services, reverse-proxied by Caddy on the Pi.

### The deploy model

**LAN push, never CI.** You develop at home. The Pi lives at home. There is no reason to go through the public internet to move a build between them.

- Dev machine builds (`pnpm build` → `dist/`)
- Dev machine rsyncs `dist/` to the Pi over SSH, over the LAN
- Pi serves it via Caddy
- Cloudflare Tunnel exposes only Caddy's local port 8080 to the public internet, as HTTPS

The Pi's SSH port is **never** exposed — not through the Tunnel, not through port forwarding, not through any other proxy. Only the LAN can reach it.

### One-time Pi setup

The spec package ships `pi/setup.sh`, `pi/Caddyfile`, and `pi/README.md`. Copy the `pi/` folder to the Pi and run `setup.sh` after editing `LAN_SUBNET` at the top to match your network.

`setup.sh` does:

1. System update + installs: `curl git rsync ufw avahi-daemon caddy`
2. Hardens sshd: disables password auth, disables root login, requires pubkey only
3. UFW firewall: default deny incoming, allow SSH from `LAN_SUBNET` only, allow Caddy's local port
4. Sets hostname for mDNS discovery (`<hostname>.local`)
5. Installs Caddy and drops the shipped `Caddyfile` into place
6. Creates `/var/www/lab`

**Before running `setup.sh`:**

- SSH to the Pi
- Paste your dev machine's `~/.ssh/id_ed25519.pub` into `~/.ssh/authorized_keys` on the Pi
- Verify you can SSH in using your key (keep the current session open as a safety net)
- THEN run `setup.sh`

If you lock yourself out of SSH, you'll need keyboard + monitor on the Pi to recover.

### Cloudflare Tunnel (not automated in setup.sh — interactive auth)

After `setup.sh` finishes, finish the Cloudflare side manually:

```bash
# install cloudflared (if not already in setup.sh's apt list)
curl -L --output cloudflared.deb \
  https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-arm64.deb
sudo dpkg -i cloudflared.deb

# authenticate (opens a browser on your dev machine)
cloudflared tunnel login

# create the tunnel
cloudflared tunnel create portfolio-lab

# route DNS — assumes your domain is on Cloudflare
cloudflared tunnel route dns portfolio-lab lab.<yourdomain>
```

Config at `~/.cloudflared/config.yml`:

```yaml
tunnel: portfolio-lab
credentials-file: /home/<pi-user>/.cloudflared/<tunnel-uuid>.json

ingress:
  - hostname: lab.<yourdomain>
    service: http://localhost:8080
  - service: http_status:404
```

**Critical:** the `ingress` list has only the web hostname. Do **not** add an SSH ingress. Do not add a path for anything administrative. Cloudflare Tunnel is strictly for serving the static site on 443.

Install as a service:

```bash
sudo cloudflared service install
sudo systemctl start cloudflared
sudo systemctl enable cloudflared
```

### Dev machine setup

Configure an SSH alias in `~/.ssh/config`:

```
Host pi
    HostName portfolio-pi.local
    User pi
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
    ServerAliveInterval 30
```

(Change `portfolio-pi.local` to the Pi's static LAN IP if mDNS is unreliable on your network — recommended regardless: set a DHCP reservation on your router.)

### LAN push deploy

`scripts/deploy-lab.sh` handles the deploy:

```bash
./scripts/deploy-lab.sh            # build + deploy
./scripts/deploy-lab.sh --rebuild  # force rebuild even if dist/ exists
PI_HOST=pi.local ./scripts/deploy-lab.sh  # override host
```

The script's first move is to check whether the Pi is reachable over SSH on the LAN. If not (you're on the road, Pi is offline, DNS is wrong), it exits with a clear message and does not touch anything.

### DNS summary

At your DNS provider (Cloudflare recommended, since the Tunnel uses it anyway):

| Type  | Name  | Value                            | Notes                                        |
|-------|-------|----------------------------------|----------------------------------------------|
| A     | @     | 185.199.108.153                  | GitHub Pages                                 |
| A     | @     | 185.199.109.153                  | GitHub Pages                                 |
| A     | @     | 185.199.110.153                  | GitHub Pages                                 |
| A     | @     | 185.199.111.153                  | GitHub Pages                                 |
| CNAME | www   | `<username>.github.io`           | Redirects to apex                            |
| CNAME | lab   | `<tunnel-id>.cfargotunnel.com`   | Created automatically by `cloudflared tunnel route dns` |

## Optional: pull-based safety net

If you want deploys to also happen even when you're away from the LAN (or want the Pi to self-heal from git), add a pull-based fallback alongside (not instead of) LAN push.

On the Pi, `/opt/portfolio-deploy.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail
REPO_DIR=/opt/portfolio
WEB_ROOT=/var/www/lab
LOCK=/tmp/portfolio-deploy.lock

exec 9>"$LOCK"
flock -n 9 || { echo "already running"; exit 0; }

cd "$REPO_DIR"
BEFORE=$(git rev-parse HEAD)
git fetch --quiet origin main
AFTER=$(git rev-parse origin/main)
[ "$BEFORE" = "$AFTER" ] && exit 0

git reset --hard origin/main
pnpm install --frozen-lockfile --prod=false
pnpm build
sudo rsync -a --delete dist/ "${WEB_ROOT}/"
echo "deployed ${AFTER:0:7}"
```

Systemd timer at `/etc/systemd/system/portfolio-deploy.timer`:

```
[Unit]
Description=Check for portfolio updates every 30 minutes

[Timer]
OnBootSec=5min
OnUnitActiveSec=30min
RandomizedDelaySec=60

[Install]
WantedBy=timers.target
```

Matching `.service`:

```
[Unit]
Description=Pull and deploy portfolio
After=network-online.target

[Service]
Type=oneshot
User=pi
ExecStart=/opt/portfolio-deploy.sh
```

Enable: `sudo systemctl enable --now portfolio-deploy.timer`.

This is strictly a backup. LAN push remains the primary flow.

## Travel option — WireGuard

If you need to deploy while away, don't open ports on the Pi. Set up a WireGuard server on your home router (most modern routers support it natively: UniFi, OpenWrt, pfSense, OPNsense, GL.iNet). Connect from your laptop, appear on the LAN virtually, and `./scripts/deploy-lab.sh` works unchanged.

If your router does not support WireGuard, run a WireGuard server on the Pi itself — but bind it only to the LAN interface and forward only the WireGuard UDP port on the router (not SSH). This is the one exception to "no new inbound ports on the Pi"; WireGuard is cryptographically silent to unauthenticated probes, unlike SSH.

## Monitoring (optional)

Install `uptime-kuma` on the Pi for a self-hosted uptime dashboard. If you do, serve it on another port behind Caddy and reference it from the lab subdomain — a public uptime page is a credibility signal for a security portfolio. Do not expose its admin UI; put it behind Cloudflare Access.
