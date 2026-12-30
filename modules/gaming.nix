{ pkgs, lib, ... }:

{
  imports = [
    (import ../packages/appimage.nix { inherit pkgs lib; } {
      sourceKey = "hydra-launcher";
      pname = "hydra-launcher";
      description = "Hydra Launcher";
      desktopName = "hydralauncher.desktop";
    })
  ];

  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.hydra-launcher.enable = true;

  # protonplus and prismlauncher moved to the VICTUS home fragment
  # (home.packages); the modules above cover the system side.
}
