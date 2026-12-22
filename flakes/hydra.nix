# flakes/hydra.nix
{ config, pkgs, lib, ... }:
let
  sources = pkgs.callPackage ../_sources/generated.nix { };
  hydraSrc = sources.hydra-launcher;

  pname = "hydra-launcher";
  version = hydraSrc.version;
  src = hydraSrc.src;

  appimageContents = pkgs.appimageTools.extractType2 { inherit pname version src; };

  hydraPkg = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    extraInstallCommands = ''
      install -m 444 -D ${appimageContents}/hydralauncher.desktop $out/share/applications/hydralauncher.desktop
      substituteInPlace $out/share/applications/hydralauncher.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=${pname}'
      cp -r ${appimageContents}/usr/share/icons $out/share/ || true
    '';
  };
in
{
  options.programs.hydra-launcher.enable = lib.mkEnableOption "Hydra Launcher";

  config = lib.mkIf config.programs.hydra-launcher.enable {
    environment.systemPackages = [ hydraPkg ];
  };
}
