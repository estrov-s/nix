{ config, pkgs, username, ... }:

{
  imports = [ ./hardware-configuration.nix ../../modules/desktop.nix ../../modules/ytm-rs.nix ];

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
    trusted-users = [ "root" username ];
  };

  programs.ytm-rs.enable = true;
  environment.systemPackages = with pkgs; [
    wget
    librewolf
    river
    river-channel
    rhine
    grim
    slurp
    niri
    alacritty
    swaybg
    wl-clipboard
    wayneko
    brotli
	swaylock
	mako
	waybar
	(python3.withPackages (ps: [ ps.requests ]))
	sublime4
	desktop-file-utils
	glib-networking
	cmatrix
  ];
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
 users.users.${username}.openssh.authorizedKeys.keys = [
 	"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOLbz6XBVnYfaNbk63bFz6chC9PqviLfUPdjkNwtJeGi thief@ARCH-TMAIN"
 ];
 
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
