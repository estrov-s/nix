#!/usr/bin/env bash
# Sync the nixos repo from the X201, build the X201 system closure here,
# and push the closure back to the X201 (delta only).
# Afterwards, on the X201 run:
#   sudo nixos-rebuild switch --flake ~/nixos#X201
set -euo pipefail

REPO="$(dirname "$(readlink -f "$0")")/.."
X201="${X201_HOST:-thief@192.168.4.34}"

# nix may not be on the PATH of a non-interactive shell
NIX="$(command -v nix || echo /nix/var/nix/profiles/default/bin/nix)"

echo "==> Pulling repo from $X201"
# -u: skip files that are already newer locally, so edits made here are not
#     clobbered by older copies on the X201 (and vice versa).
# .git and *.bak are excluded: local history and backups stay untouched.
if rsync -au --exclude='.git' --exclude='*.bak' "$X201:nixos/" "$REPO/"; then
	echo "==> Repo synced from $X201"
else
	echo "warn: $X201 unreachable — building from the local tree" >&2
fi

git -C "$REPO" status --short || true

echo "==> Building X201 toplevel from $REPO"
TOPLEVEL="$("$NIX" build --no-link --print-out-paths "$REPO#nixosConfigurations.X201.config.system.build.toplevel")"

echo "==> Pushing closure to $X201"
"$NIX" copy --to "ssh://$X201" "$TOPLEVEL"

echo "==> Done. On the X201 run:"
echo "    sudo nixos-rebuild switch --flake ~/nixos#X201"