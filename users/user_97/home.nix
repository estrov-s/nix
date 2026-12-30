{ hostname, pkgs, ... }:

{
  imports = [
    ../../home/common.nix
    # This host's home fragment (its dotfiles and user apps).
    ../../hosts/${hostname}/home.nix
  ];

  # Apps shared by every host (were desktop.nix systemPackages).
  home.packages = with pkgs; [
    fuzzel
    kdePackages.dolphin
    iets # fast nix client; upstream also ships a nixosModule for classic mode
  ];

  home.stateVersion = "26.11";
}
