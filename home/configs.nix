{ lib, ... }:

# Common dotfile baselines for every user on every host. Each entry is
# lib.mkDefault, so a host fragment (hosts/<host>/home.nix) wins over it
# with a plain xdg.configFile entry — a whole-directory replacement sourced
# from hosts/<host>/configs/<app> — or opts out of an app it doesn't use
# with "<app>".enable = false. The trees live in ./configs/<app>/.
{
  xdg.configFile = {
    "mako" = {
      source = lib.mkDefault ./configs/mako;
      recursive = lib.mkDefault true;
    };
    "river" = {
      source = lib.mkDefault ./configs/river;
      recursive = lib.mkDefault true;
    };
    "waybar" = {
      source = lib.mkDefault ./configs/waybar;
      recursive = lib.mkDefault true;
    };
  };
}