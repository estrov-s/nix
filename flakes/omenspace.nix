{ config, lib, pkgs, inputs, ... }:
let
  omenPkg = inputs.omen-space.packages.${pkgs.stdenv.hostPlatform.system}.omen-space;
  patchDriver = drv:
    if (drv.pname or "") == "omen-space-driver" then
      drv.overrideAttrs (old: {
        makeFlags = lib.pipe (old.makeFlags or "") [
          (builtins.replaceStrings [
            " --eval=undefine modules"
            " --eval=undefine src"
            "--eval=undefine modules"
            "--eval=undefine src"
          ] [ "" "" "" "" ])
        ];
      })
    else
      drv;
in
{
  
}
