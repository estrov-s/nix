{ lib, users, ... }:

# One account per entry of the flake's `users` attrSet (see flake.nix).
# Hosts extend an account with users.users.<name>.* (extraGroups,
# openssh.authorizedKeys, ...) in their default.nix; lists merge.
{
  users.users = lib.mapAttrs (name: u: {
    isNormalUser = true;
    description = u.description or name;
    extraGroups = u.extraGroups or [ ];
  }) users;
}