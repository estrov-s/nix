{ config, pkgs, inputs, username, ... }:

let
  sunbirdPackages = import ../../packages/sunbird.nix {
    inherit pkgs;
  };

in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/desktop.nix
    ../../modules/gaming.nix
    ../../modules/ytm-rs.nix
    ../../modules/omen-space.nix
  ];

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

  users.users.${username}.extraGroups = [
      "omen-hw"
  ];
  systemd.defaultUnit = "graphical.target";
  services.upower.enable = true;
  services.blueman.enable = true;
  programs.omen-space.enable = true;
  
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
  	kitty
  	noctalia
  	pciutils
  	fastfetch
  	ryzenadj
  	jq
  	nvfetcher
  	qdiskinfo
  	qdirstat
  	smartmontools
  	
  	sunbirdPackages.packages.${pkgs.stdenv.hostPlatform.system}.sunbird
  	sunbirdPackages.packages.${pkgs.stdenv.hostPlatform.system}.sunbirdInstaller

  	gst_all_1.gstreamer
  ];

  system.stateVersion = "26.11";   # the release first installed on that machine
}

