{ hostname, pkgs, lib, ... }:

{
  imports = [
    ../../home/common.nix
    # This host's home fragment (its dotfiles and user apps).
    ../../hosts/${hostname}/home.nix
  ];

  # Apps shared by every host (were desktop.nix systemPackages).
  home.packages = with pkgs; [
    umu-launcher
    fuzzel
    kdePackages.dolphin
    iets # fast nix client; upstream also ships a nixosModule for classic mode
  ];
  

  # User-level dotfile overrides — the layer above hosts/<host>/home.nix.
  # Trees live in users/<name>/configs/<app>/; lib.mkForce makes a user
  # entry beat both the common mkDefault baselines and a host's plain one
  # (two plain definitions of the same option error):
  #   xdg.configFile."mako".source = lib.mkForce ./configs/mako;
  # If a host opted an app out (VICTUS: "mako".enable = false), add
  #   enable = lib.mkForce true;
  # here too. Keep home.packages plain — lists merge across all layers.

  xdg.configFile."micro/plug".source = lib.mkForce ./configs/micro/plug;

  home.stateVersion = "26.11";
}
