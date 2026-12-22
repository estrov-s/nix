{ config, lib, hostname, flakeDir, ... }:

let
  root = ../.;

  # Discover directories and link each one into ~/.config
  linkDir = dir:
    let
      path = root + "/${dir}";
    in
    lib.optionalAttrs (builtins.pathExists path)
      (lib.mapAttrs'
        (name: type:
          lib.nameValuePair name {
            source = config.lib.file.mkOutOfStoreSymlink
              "${flakeDir}/${dir}/${name}";
          })
        (lib.filterAttrs
          (name: type: type == "directory")
          (builtins.readDir path)));
in
{
  xdg.configFile =
    linkDir "configs/common"
    // linkDir "hosts/${hostname}/configs";
}
