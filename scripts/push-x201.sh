#!/usr/bin/env bash
# Build the X201 system closure on this machine and push it to the X201.
# Only the delta is transferred. Afterwards, on the X201 run:
#   sudo nixos-rebuild switch --flake ~/nixos#X201
set -euo pipefail

REPO="$(dirname "$(readlink -f "$0")")/.."
X201="${X201_HOST:-thief@192.168.4.34}"

# nix may not be on the PATH of a non-interactive shell
NIX="$(command -v nix || echo /nix/var/nix/profiles/default/bin/nix)"

echo "==> Building X201 toplevel from $REPO"
TOPLEVEL="$("$NIX" build --no-link --print-out-paths "$REPO#nixosConfigurations.X201.config.system.build.toplevel")"

echo "==> Pushing closure to $X201"
"$NIX" copy --to "ssh://$X201" "$TOPLEVEL"

echo "==> Done. On the X201 run:"
echo "    sudo nixos-rebuild switch --flake ~/nixos#X201"
