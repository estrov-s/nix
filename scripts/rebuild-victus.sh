#!/usr/bin/env bash
set -euo pipefail

action="${1:-switch}"
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
src_dir="/var/cache/omen-space-src"
patch_file="$repo_root/patches/omen-space-makeflags.patch"

upstream_rev="$(jq -r '.nodes["omen-space"].locked.rev' "$repo_root/flake.lock")"

if [ ! -d "$src_dir/.git" ]; then
  sudo mkdir -p "$src_dir"
  sudo chown "$USER":"$(id -gn)" "$src_dir"
  git clone https://github.com/omenspace/omen-space.git "$src_dir"
fi

git -C "$src_dir" fetch --depth=1 origin "$upstream_rev"
git -C "$src_dir" checkout --detach FETCH_HEAD
git -C "$src_dir" checkout -- .
git -C "$src_dir" apply --check "$patch_file"
git -C "$src_dir" apply "$patch_file"

cd "$repo_root"
sudo nixos-rebuild "$action" --flake .#VICTUS \
  --override-input omen-space "path:$src_dir"
