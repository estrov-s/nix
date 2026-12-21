{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  fileSystems."/boot/efi" = {
    device = "/dev/disk/by-uuid/3B8B-198E";
    fsType = "vfat";
  };
  
  boot.loader.efi.efiSysMountPoint = "/boot/efi";
  
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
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
  ];

  system.stateVersion = "26.11";   # the release first installed on that machine
}
