#!/bin/sh

nix shell "github:NixOS/nixpkgs/$(jq -r '.nodes.nixpkgs.locked.rev' flake.lock)#nvfetcher" \
  -c nvfetcher -c packages/nvfetcher.toml -o packages/_sources
