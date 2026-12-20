{ config, lib, hostname, ... }:

let
  repo = "${config.home.homeDirectory}/nixos";

  # dir is relative to the repo root
  linkDir = dir:
    lib.optionalAttrs (builtins.pathExists (../. + "/${dir}"))
      (lib.mapAttrs (name: _: {
        source = config.lib.file.mkOutOfStoreSymlink "${repo}/${dir}/${name}";
      }) (builtins.readDir (../. + "/${dir}")));
in
{
  xdg.configFile =
    linkDir "configs/common" // linkDir "hosts/${hostname}/configs";
}
