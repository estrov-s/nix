{ pkgs, ... }:

let
  sunbirdPackages = import ../../packages/sunbird.nix { inherit pkgs; };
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

  # This machine's keyboard differs from the gb default in modules/common.nix.
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  console.keyMap = "us";

  users.users.thief.extraGroups = [ "omen-hw" ];
  systemd.defaultUnit = "graphical.target";
  services.blueman.enable = true;
  # The module installs noctalia (was a bare systemPackage).
  programs.noctalia.enable = true;
  programs.omen-space.enable = true;
  programs.ytm-rs.enable = true;

  environment.systemPackages = with pkgs; [
    kitty
    pciutils
    ryzenadj

    sunbirdPackages.packages.${pkgs.stdenv.hostPlatform.system}.sunbird
    sunbirdPackages.packages.${pkgs.stdenv.hostPlatform.system}.sunbirdInstaller

    gst_all_1.gstreamer
  ];

  system.stateVersion = "26.11";   # the release first installed on that machine
}