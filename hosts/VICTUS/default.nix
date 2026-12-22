{ config, pkgs, inputs, ... }:

let
  sunbirdPackages = import ../../flakes/sunbird.nix {
    inherit pkgs;
  };

in 
{


  imports = [ ./hardware-configuration.nix 
  			  ../../flakes/ytm-rs.nix
  			  ../../flakes/omenspace.nix
			  ../../flakes/hydra.nix
  			  inputs.omen-space.nixosModules.default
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

  home-manager.users.thief = {
    programs.librewolf = {
      enable = true;
      # Enable WebGL, cookies and history
      settings = {
        "webgl.disabled" = false;
        "privacy.resistFingerprinting" = false;
        "privacy.clearOnShutdown.history" = false;
        "privacy.clearOnShutdown.cookies" = false;
        "network.cookie.lifetimePolicy" = 0;
      };
    };
  };
  users.users.thief.extraGroups = [
      "omen-hw"
  ];
  nixpkgs.config.allowUnfree = true;
  systemd.defaultUnit = "graphical.target";
  services.upower.enable = true;
  services.blueman.enable = true;
  programs.niri.enable = true;
  programs.omen-space.enable = true;
  programs.steam.enable = true;
  programs.gamemode.enable = true;
  programs.hydra-launcher.enable = true;
  
  programs.nix-ld.enable = true;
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
  	fuzzel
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
  	fastfetch
  	ryzenadj
  	jq
  	protonplus
  	prismlauncher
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

