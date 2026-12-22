{ config, pkgs, ... }:

let
  sunbirdPackages = import ../../flakes/sunbird.nix {
    inherit pkgs;
  };

in 
{


  imports = [ ./hardware-configuration.nix ../../flakes/ytm-rs.nix];

  
  
  boot.loader = {
    grub = {
      enable = true;
      efiSupport = true;
      devices = [ "nodev" ];
      configurationLimit = 50;
    };
  
    efi = {
      efiSysMountPoint = "/boot";
      canTouchEfiVariables = true;
    };
  
    systemd-boot.enable = false;
  };
  
  boot.plymouth.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  console.keyMap = "us";

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8192;
    }
  ];

  nixpkgs.config.allowUnfree = true;
  systemd.defaultUnit = "graphical.target";
  services.upower.enable = true;
  services.blueman.enable = true;
  programs.niri.enable = true;
  
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc
    zlib
    glib
    gtk3
    libGL
  
    # X11 / Wayland
    libxkbcommon
    wayland
    libx11
    libxcb
    libxcursor
    libxrandr
    libxi
    libxrender
    libxscrnsaver
    libxtst
  
    # Audio
    alsa-lib
    libpulseaudio
    dbus
    openssl
  ];
  environment.systemPackages = with pkgs; [
  	kitty
  	fuzzel
  	librewolf
  	xwayland-satellite
  	kdePackages.dolphin
  	btop
  	tree
  	swayidle
  	noctalia
  	wireplumber
  	ffmpeg
  	playerctl
  	appimage-run
  	pciutils
  	sunbirdPackages.packages.${pkgs.stdenv.hostPlatform.system}.sunbird
  	sunbirdPackages.packages.${pkgs.stdenv.hostPlatform.system}.sunbirdInstaller
  ];

  system.stateVersion = "26.11";   # the release first installed on that machine
}

