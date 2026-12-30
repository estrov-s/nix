# nix

NixOS configurations for the machines in `hosts/`, with home-manager built in:
one `nixos-rebuild switch` updates the system and the home configuration
together. `flake.lock` and `packages/_sources/` are committed — together they
are the reproducibility contract for this repo.

## Layout

```
flake.nix                     inputs, the `users` attrSet, host wiring
users/<name>/                 per-user home-manager module
  thief/home.nix                imports home/common.nix + the host's home
                               fragment, plus apps shared by every host
home/common.nix               home settings shared by every user
home/configs.nix              common dotfile baselines (mkDefault entries)
home/configs/                 the common dotfile trees
modules/                      NixOS modules
  common.nix                   locale, accounts, swap, nix settings, audio,
                               greetd, base packages
  users.nix                    builds users.users from the flake's `users` attrSet
  desktop.nix                  niri, nix-ld + the shared compatibility libraries,
                               desktop tools
  gaming.nix                   steam, gamemode, hydra-launcher (AppImage)
  omen-space.nix               omen-space package + its out-of-tree driver
  valhalla.nix                 fonts + grub theme from the valhalla-dots input
  ytm-rs.nix                   ytm-rs AppImage module (source: packages/_sources)
hosts/<HOST>/                 one directory per machine; every directory here
  default.nix                    becomes a nixosConfiguration (auto-discovered)
  hardware-configuration.nix    generated per machine, keep as-is
  home.nix                     that host's home fragment: dotfiles as
                               xdg.configFile entries + host-specific
                               home.packages
  configs/                     the dotfile trees home.nix references
packages/                     package definitions
  _sources/                    nvfetcher-pinned sources (generated; commit)
  appimage.nix                 AppImage → NixOS module helper
  sunbird.nix                  sunbird launcher + its installer
.sops.yaml                    sops recipients + creation rules
secrets/                      sops-encrypted account password hashes
  secrets.yaml                 users.<name> → yescrypt hashes
scripts/                      new-host, nvfetcher.sh, push-x201.sh
```

## Rebuild a machine

```bash
sudo nixos-rebuild switch --flake /home/thief/nixos#VICTUS    # or #X201
```

System and home (for every user in the flake's `users` attrSet) rebuild
together.

## Adding a host

```bash
scripts/new-host NAME [uefi|bios]
# on the machine:
nixos-generate-config --show-hardware-config > hosts/NAME/hardware-configuration.nix
git add -A                      # new files must be tracked or the flake can't see them
sudo nixos-rebuild switch --flake .#NAME
```

## Adding a user

1. `flake.nix`: add an entry to the `users` attrSet (`description`, `extraGroups`).
2. `users/<name>/home.nix`: copy `users/thief/home.nix`.
3. Machine-specific bits (authorized keys, extra groups) go in that host's
   `default.nix` under `users.users.<name>.*` — lists merge across modules.
4. Password: add a `users.<name>` key to `secrets/secrets.yaml`
   (`sops secrets/secrets.yaml`) — `modules/users.nix` wires every attrSet
   entry to its secret automatically. See "Secrets" below.

Every user in the attrSet gets an account and a home on every host. Host
fragments (`hosts/<HOST>/home.nix`) are shared by all users on that host;
split them per user if that ever needs to differ.

## Dotfiles

Three layers (common → host → user), all explicit `xdg.configFile` entries.
Everything is **copied into the store**: after editing a dotfile, run a
rebuild — there are no live symlinks any more (the old `home/configs.nix`
auto-discovery mechanism linked them out of the checkout; it is gone).

- **Common baselines** — `home/configs/<app>/` trees, wired in
  `home/configs.nix` (imported by `home/common.nix`, so every user gets them)
  with `lib.mkDefault`: mako and river today.
- **Host overrides** — `hosts/<HOST>/configs/<app>/` trees, wired in
  `hosts/<HOST>/home.nix` with plain definitions. A plain entry beats the
  common `mkDefault` for the same app (whole-directory replacement);
  `"<app>".enable = false` opts a host out of a common app it doesn't use
  (VICTUS does this for mako/river).
- **User overrides** — `users/<name>/configs/<app>/` trees, wired in
  `users/<name>/home.nix` with `lib.mkForce`, so a user beats both the
  common baselines and a host entry. (`home.packages` stays plain: lists
  merge across all three layers.)

The priority ladder behind this: `lib.mkDefault` (1500) < plain (100) <
`lib.mkForce` (50). Two plain definitions of the same option error out;
lists merge regardless of priority.

For a per-file override instead of per-app, define file-level entries
(`"<app>/<file>"`) — but don't mix them with a directory-level entry
for the same app; list every file of that app explicitly.

## Secrets (account passwords)

Every account in the flake's `users` attrSet gets
`users.users.<name>.hashedPasswordFile` pointing at a sops secret
(`users/<name>` in `secrets/secrets.yaml`, declared `neededForUsers` in
`modules/users.nix` so it's decrypted before the account is created).
Machines decrypt with their own SSH host key (`sops.age.sshKeyPaths` in
`modules/common.nix`); your personal age key is only for editing.

One-time setup:

```bash
# 1. your editing key (age-keygen isn't on PATH on the bare machines)
mkdir -p ~/.config/sops/age
nix-shell -p age --run "age-keygen -o ~/.config/sops/age/keys.txt"
# 2. each host's recipient (run on that machine)
nix-shell -p ssh-to-age --run 'cat /etc/ssh/ssh_host_ed25519_key.pub | ssh-to-age'
# 3. paste the age1... strings into .sops.yaml, then create the secrets file
nix-shell -p sops age --run "sops secrets/secrets.yaml"
```

Hashes come from `mkpasswd -s` (yescrypt; `nix-shell -p mkpasswd` — not
installed by default). Notes:

- With the default `users.mutableUsers = true`, a hash is applied only when
  the account is first created — existing accounts keep their password.
- `secrets/secrets.yaml` currently holds placeholders; replace them before
  the first rebuild on a machine where the account doesn't exist yet.
- Adding a host: add its recipient to `.sops.yaml`, then
  `nix-shell -p sops --run "sops updatekeys secrets/secrets.yaml"`.

## Updating inputs

```bash
nix flake update        # nixpkgs, home-manager, omen-space, valhalla-dots
scripts/nvfetcher.sh    # refresh packages/_sources (AppImage pins)
```

nvfetcher itself runs from the nixpkgs revision in `flake.lock`, so source
pins don't drift with whatever nix is on your PATH. Commit `flake.lock` and
`_sources/` together with the update.

## X201 deployment

`scripts/push-x201.sh` syncs the repo from the X201, builds its toplevel
here, copies the closure over ssh, and prints the `nixos-rebuild switch` to
run there. It reads `lib.username` and `lib.flakeDir` from the flake — if the
primary user or the checkout path ever changes, update both places.

## Notes

- `nixpkgs.config.allowUnfree = true` is set in `modules/common.nix`; the
  flake-level `pkgs` import (used for `packages/sunbird.nix`) matches it.
- `home-manager.useGlobalPkgs/useUserPackages` — home uses the system's pkgs,
  one package set per machine.
- `programs.nix-ld.libraries` in `modules/desktop.nix` is the shared list;
  nixpkgs' nix-ld module adds its own defaults (systemd/nix deps) on top.
- The only runtime-fetched, unpinned piece is `sunbird-install`
  (`packages/sunbird.nix`), which downloads Sunbird's installer on demand.
- ytm-rs and hydra-launcher are installed as pinned AppImages via
  `packages/appimage.nix`; `packages/ytm-rs.nix` (a source build) was removed
  as dead code — see git history if it's ever wanted back.
- Package placement: `environment.systemPackages` is for what needs the whole
  system (tty/rescue tools, hardware and setuid helpers, shared libraries);
  everything user-facing lives in `home.packages` — `users/thief/home.nix`
  across hosts, `hosts/<HOST>/home.nix` per host. Apps with an upstream module
  enable the module instead of a bare package: `programs.niri` (X201),
  `programs.noctalia` (VICTUS), `programs.librewolf` (both).
- The niri module stays enabled on X201 even though it currently runs river,
  so switching DEs is just a session choice.
- wireplumber needs no package: `services.pipewire.wireplumber.enable`
  defaults to `pipewire.enable`.