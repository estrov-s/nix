{ pkgs, ... }:

{
  programs.librewolf.enable = true;

  # Host-specific dotfiles (store copies; rebuild after editing).
  xdg.configFile = {
    "niri" = {
      source = ./configs/niri;
      recursive = true;
    };
    "noctalia" = {
      source = ./configs/noctalia;
      recursive = true;
    };

    # The common mako/river baselines (home/configs.nix) aren't used
    # on this host — the niri/noctalia stack replaces them.
    "mako".enable = false;
    "river".enable = false;
  };

  # User apps for this host (were environment.systemPackages in
  # default.nix / gaming.nix).
  home.packages = with pkgs; [
    qdiskinfo
    qdirstat
    prismlauncher
    protonplus
  ];
}