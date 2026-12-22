{ ... }:

{
  imports = [ ../../home/common.nix ];

  programs.librewolf.enable = true;
  
  home.stateVersion = "26.11";

}
