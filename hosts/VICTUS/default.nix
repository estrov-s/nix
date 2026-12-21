{ config, pkgs, ... }:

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
  programs.niri.enable = true;
  
  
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
  	upower
  ];

  system.stateVersion = "26.11";   # the release first installed on that machine
}
