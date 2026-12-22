{ pkgs, ... }:

# Wayland desktop shared by both laptops.
{
  programs.niri.enable = true;
  # Each host adds its own programs.nix-ld.libraries.
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    fuzzel
    xwayland-satellite
    kdePackages.dolphin
    tree
    swayidle
    wireplumber
    ffmpeg
    playerctl
    appimage-run
  ];
}
