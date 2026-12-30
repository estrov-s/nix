{ lib, users, config, ... }:

# One account per entry of the flake's `users` attrSet (see flake.nix).
# Hosts extend an account with users.users.<name>.* (extraGroups,
# openssh.authorizedKeys, ...) in their default.nix; lists merge.
#
# Passwords: every account's hash is a sops secret — "users/<name>" in
# secrets/secrets.yaml (encrypted; hosts decrypt with their SSH host key,
# see modules/common.nix). neededForUsers = true makes sops-nix decrypt it
# to /run/secrets-for-users before user creation. NOTE: with the default
# users.mutableUsers = true the hash is only applied when the account is
# first created — existing accounts keep whatever password they already
# have.
{
  sops.secrets = lib.mapAttrs' (name: _:
    lib.nameValuePair "users/${name}" { neededForUsers = true; }
  ) users;

  users.users = lib.mapAttrs (name: u: {
    isNormalUser = true;
    description = u.description or name;
    extraGroups = u.extraGroups or [ ];
    hashedPasswordFile = config.sops.secrets."users/${name}".path;
  }) users;
}