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

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8192;
    }
  ];

  environment.systemPackages = with pkgs; [
  	niri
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
