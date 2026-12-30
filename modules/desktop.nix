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

  # fuzzel and dolphin moved to home.packages (users/thief/home.nix);
  # wireplumber needs no package entry — services.pipewire.wireplumber
  # is default-enabled with pipewire and runs the daemon.
  environment.systemPackages = with pkgs; [
    xwayland-satellite
    swayidle
    ffmpeg
    playerctl
    appimage-run
  ];
}
