{ hostname, pkgs, ... }:

{
  imports = [
    ../../home/common.nix
    # This host's home fragment (its dotfiles and user apps).
    ../../hosts/${hostname}/home.nix
  ];

  # Desktop apps shared by every host (were desktop.nix systemPackages).
  home.packages = with pkgs; [
    fuzzel
    kdePackages.dolphin
  ];

  home.stateVersion = "26.11";
}