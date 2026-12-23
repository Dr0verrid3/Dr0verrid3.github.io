#!/usr/bin/env bash
# LAN-only deploy to the Pi. Never runs in CI.
# Dev machine builds dist/, rsyncs to Pi over SSH on the home LAN.
#
# Usage:
#   ./scripts/deploy-lab.sh              # build + deploy (skips build if dist/ exists)
#   ./scripts/deploy-lab.sh --rebuild    # force rebuild
#   PI_HOST=pi.local ./scripts/deploy-lab.sh   # override host
#
# Pre-reqs on the dev machine:
#   - SSH key loaded for the Pi (ssh-add if needed)
#   - ~/.ssh/config has a 'pi' Host alias (see docs/deployment.md)
#   - on the home LAN (the script verifies this)

set -euo pipefail

HOST="${PI_HOST:-pi}"
REMOTE_ROOT="${PI_REMOTE_ROOT:-/var/www/lab}"
BUILD_DIR="dist"

# ---- pre-flight: reachable on the LAN? -------------------------------------
if ! ssh -o ConnectTimeout=3 -o BatchMode=yes "$HOST" true 2>/dev/null; then
    echo "error: can't reach '$HOST' over SSH." >&2
    echo >&2
    echo "  are you on the home LAN?" >&2
    echo "  is the Pi awake?" >&2
    echo "  is '$HOST' defined in ~/.ssh/config (see docs/deployment.md)?" >&2
    echo >&2
    echo "  debug with:   ssh -v $HOST" >&2
    exit 1
fi

# ---- build (skip if dist/ exists, unless --rebuild) ------------------------
if [[ ! -d "$BUILD_DIR" ]] || [[ "${1:-}" == "--rebuild" ]]; then
    echo "> building"
    pnpm build
else
    echo "> using existing $BUILD_DIR/ (pass --rebuild to force)"
fi

# ---- deploy ---------------------------------------------------------------
echo "> deploying to ${HOST}:${REMOTE_ROOT}"
rsync -avz --delete \
    --exclude='.DS_Store' \
    --exclude='.git' \
    "${BUILD_DIR}/" \
    "${HOST}:${REMOTE_ROOT}/"

echo "> done"
echo "  visit: https://lab.<yourdomain>"
