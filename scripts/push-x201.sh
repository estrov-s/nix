#!/usr/bin/env bash
# Sync the nixos repo from the X201, build the X201 system closure here,
# and push the closure back to the X201 (delta only).
# Afterwards, on the X201 run:
#   sudo nixos-rebuild switch --flake <repo>#X201
set -euo pipefail

REPO="$(dirname "$(readlink -f "$0")")/.."
# nix may not be on the PATH of a non-interactive shell
NIX="$(command -v nix || echo /nix/var/nix/profiles/default/bin/nix)"

# Username and repo location are defined once, in flake.nix
FLAKE_USER="$("$NIX" eval --raw "$REPO#lib.username")"
FLAKE_DIR="$("$NIX" eval --raw "$REPO#lib.flakeDir")"
X201="${X201_HOST:-$FLAKE_USER@192.168.4.34}"

git -C "$REPO" remote get-url x201 >/dev/null 2>&1 || \
	git -C "$REPO" remote add x201 "$X201:$FLAKE_DIR"

echo "==> Pulling repo from $X201"
# git-over-ssh carries real commits (and their history); ff-only merge so a
# diverged history never leaves the tree in a conflicted state.
if git -C "$REPO" fetch x201 master; then
	if git -C "$REPO" merge --ff-only x201/master; then
		echo "==> Repo synced from $X201"
	else
		echo "warn: histories diverged — merge/rebase x201/master manually;" >&2
		echo "      building from the local tree" >&2
	fi
else
	# fallback: copy plain files (picks up uncommitted edits on the X201 too)
	echo "warn: fetch failed — falling back to rsync" >&2
	rsync -au --exclude='.git' --exclude='*.bak' "$X201:$FLAKE_DIR/" "$REPO/" ||
		echo "warn: $X201 unreachable — building from the local tree" >&2
fi

echo "==> Pushing repo to origin"
git -C "$REPO" push origin master || echo "warn: push to origin failed" >&2

git -C "$REPO" status --short || true

echo "==> Building X201 toplevel from $REPO"
TOPLEVEL="$("$NIX" build --no-link --print-out-paths "$REPO#nixosConfigurations.X201.config.system.build.toplevel")"

echo "==> Pushing closure to $X201"
"$NIX" copy --to "ssh://$X201" "$TOPLEVEL"

echo "==> Done. On the X201 run:"
echo "    sudo nixos-rebuild switch --flake $FLAKE_DIR#X201"