{ inputs, lib, pkgs, ... }:

# Fonts and GRUB theme from the valhallaDots source tree (flake input).
{
  fonts.packages = [
    (pkgs.runCommand "valhalla-fonts" {} ''
      mkdir -p $out/share/fonts/truetype
      cp ${inputs.valhalla-dots}/fonts/*.ttf $out/share/fonts/truetype/
    '')
  ];

  boot.loader.grub.theme = lib.mkDefault (inputs.valhalla-dots + "/grub/valhalla");
}
