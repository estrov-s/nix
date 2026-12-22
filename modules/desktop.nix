{ pkgs, ... }:

{
  programs.niri.enable = true;
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    fuzzel
    xwayland-satellite
    kdePackages.dolphin
    swayidle
    wireplumber
    ffmpeg
    playerctl
    appimage-run
  ];
}
