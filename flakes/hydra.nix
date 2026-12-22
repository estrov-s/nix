# flakes/hydra.nix
{ pkgs, lib, ... }:
let
  hydraModule = import ./appimage.nix { inherit pkgs lib; } {
    sourceKey = "hydra-launcher";
    pname = "hydra-launcher";
    optionName = "hydra-launcher";
    description = "Hydra Launcher";
    desktopName = "hydralauncher.desktop";
  };
in
{
  imports = [ hydraModule ];
}
