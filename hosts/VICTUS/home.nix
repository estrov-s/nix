{ ... }:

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

    # The common mako/river/waybar baselines (home/configs.nix) aren't used
    # on this host — the niri stack replaces them.
    "mako".enable = false;
    "river".enable = false;
    "waybar".enable = false;
  };
}