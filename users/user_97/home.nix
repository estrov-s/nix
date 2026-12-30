{ hostname, pkgs, lib, ... }:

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

  # User-level dotfile overrides — the layer above hosts/<host>/home.nix
  # (pattern documented in users/thief/home.nix). mkForce beats the common
  # mkDefault baselines; recursive stays true from home/configs.nix.
  xdg.configFile."river".source = lib.mkForce ./configs/river;

  home.stateVersion = "26.11";
}
