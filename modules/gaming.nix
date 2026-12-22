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

  environment.systemPackages = with pkgs; [
    protonplus
    prismlauncher
  ];
}
