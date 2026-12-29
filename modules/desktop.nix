{ pkgs, ... }:

{
  programs.niri.enable = true;
  programs.nix-ld.enable = true;

  # Compatibility libraries for prebuilt binaries and AppImages.
  # (Was duplicated verbatim in both hosts' default.nix.)
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    glib
    gtk3
    libGL

    # Wayland / Niri
    wayland
    wayland-protocols
    libxkbcommon

    # X11 compatibility
    libx11
    libxcb
    libXcursor
    libXrandr
    libXi
    libXrender
    libXScrnSaver
    libXtst

    # Audio and other dependencies
    alsa-lib
    dbus
    openssl
    libpulseaudio
  ];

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
