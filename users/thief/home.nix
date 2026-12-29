{ hostname, ... }:

{
  imports = [
    ../../home/common.nix
    # This host's home fragment (its dotfiles as xdg.configFile entries).
    ../../hosts/${hostname}/home.nix
  ];

  home.stateVersion = "26.11";
}