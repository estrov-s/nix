{ ... }:

{
  # Dotfiles as home-manager options (see the note in ../VICTUS/home.nix).
  xdg.configFile = {
    "mako" = {
      source = ./configs/mako;
      recursive = true;
    };
    "river" = {
      source = ./configs/river;
      recursive = true;
    };
    "waybar" = {
      source = ./configs/waybar;
      recursive = true;
    };
  };
}