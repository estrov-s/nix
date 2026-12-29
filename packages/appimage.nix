# Turns a pinned AppImage source (packages/_sources, refreshed by nvfetcher)
# into a NixOS module with a programs.<name>.enable option. Used by the
# ytm-rs and hydra-launcher modules.
{ pkgs, lib }:
{
  sourceKey,
  pname,
  optionName ? pname,
  description ? "Enable ${pname} AppImage",
  desktopName ? "${pname}.desktop",
  iconDir ? "usr/share/icons",
  extraPkgs ? (_: [ ]),
}:
let
  sources = pkgs.callPackage ./_sources/generated.nix { };
  entry = sources.${sourceKey};
  version = entry.version;
  src = entry.src;

  appimageContents = pkgs.appimageTools.extract { inherit pname version src; };

  wrappedPkg = pkgs.appimageTools.wrapType2 {
    inherit pname version src extraPkgs;
    extraInstallCommands = ''
      if [ -f "${appimageContents}/${desktopName}" ]; then
        install -m 444 -D "${appimageContents}/${desktopName}" "$out/share/applications/${desktopName}"
        substituteInPlace "$out/share/applications/${desktopName}" \
          --replace-quiet 'Exec=AppRun' "Exec=${pname}"
      fi
      if [ -d "${appimageContents}/${iconDir}" ]; then
        cp -r "${appimageContents}/${iconDir}" "$out/share/"
      fi
    '';
  };
in
{ config, ... }:
let
  cfg = config.programs.${optionName};
in
{
  options.programs.${optionName}.enable = lib.mkEnableOption description;

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ wrappedPkg ];
  };
}
