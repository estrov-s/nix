{ pkgs, lib, inputs, ... }:

{
  imports = [
  	(import ../packages/appimage.nix { inherit pkgs lib; } {
  	      sourceKey = "ytm-rs";
  	      pname = "ytm-rs";
  	      description = "Youtube Music";
  	      desktopName = "ytm-rs.desktop";
  	    })
  ];
}
