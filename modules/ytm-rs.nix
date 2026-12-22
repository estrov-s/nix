{ pkgs, lib, inputs, ... }:

{
  environment.systemPackages = [
    (import ../packages/ytm-rs.nix { inherit pkgs lib; src = inputs.ytm-rs; })
  ];
}
