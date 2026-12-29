{ ... }:

{
  programs.librewolf.enable = true;

  # Dotfiles as home-manager options: copied into the store at rebuild time,
  # so an edit here needs `nixos-rebuild switch` to take effect (the old
  # home/configs.nix linked them live out of the checkout instead).
  xdg.configFile = {
    "niri" = {
      source = ./configs/niri;
      recursive = true;
    };
    "noctalia" = {
      source = ./configs/noctalia;
      recursive = true;
    };
  };
}