{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ../../flakes/ytm-rs.nix ];

  boot.loader.grub = {
    enable = true;
    device = "/dev/sda";
    useOSProber = true;
  };
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.grub.configurationLimit = 10;
  boot.loader.grub.gfxmodeBios = "1280x800";	

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8192;
    }
  ];

  nix.settings = {
    max-jobs = 2;
    cores = 1;
    trusted-users = [ "root" "thief" ];
  };

  
  environment.systemPackages = with pkgs; [
    wget
    librewolf
    river
    river-channel
    rhine
    fuzzel
    grim
    slurp
    niri
    alacritty
    xwayland-satellite
    swaybg
    kdePackages.dolphin
    wl-clipboard
    wayneko
    brotli
	btop
	tree
	brightnessctl
	swaylock
	mako
	swayidle
	waybar
	wireplumber
	ffmpeg
	playerctl
	(python3.withPackages (ps: [ ps.requests ]))
	sublime4
	desktop-file-utils
	glib-networking
	appimage-run
	cmatrix
  ];
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      webkitgtk_4_1
      gtk3
      cairo
      gdk-pixbuf
      libsoup_3
      glib
      dbus
      alsa-lib
      libxkbcommon
    ];
  };
 users.users.thief.openssh.authorizedKeys.keys = [
 	"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOLbz6XBVnYfaNbk63bFz6chC9PqviLfUPdjkNwtJeGi thief@ARCH-TMAIN"
 ];
 
  programs.niri.enable = true;
  services.tlp.enable = true;
  
  services.displayManager.sessionPackages = [
    ((pkgs.writeTextDir "share/wayland-sessions/rhine.desktop" ''
      [Desktop Entry]
      Name=Rhine
      Comment=river compositor with the Rhine window manager
      Exec=${pkgs.river}/bin/river -c rhine
      Type=Application
    '') // { providedSessions = [ "rhine" ]; })
  ];
  security.pam.services.swaylock = {};

  system.stateVersion = "26.11";
}
