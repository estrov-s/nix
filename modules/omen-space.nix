{ config, lib, pkgs, inputs, ... }:

# Upstream's module, but with a driver that builds on current nixpkgs.
let
  cfg = config.programs.omen-space;
  omen = inputs.omen-space.packages.${pkgs.stdenv.hostPlatform.system}.omen-space;

  driver = config.boot.kernelPackages.callPackage ({ stdenv, lib, kernel }:
    let
      build = "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build";
    in
    stdenv.mkDerivation {
      pname = "omen-space-driver";
      version = "2.9.0";
      src = "${omen.src}/driver";
      hardeningDisable = [ "pic" ];
      nativeBuildInputs = kernel.moduleBuildDependencies;
      makeFlags = lib.filter (f:
        !(lib.hasPrefix "--eval=undefine" f
          || lib.hasPrefix "KBUILD_BUILD_TIMESTAMP=" f
          || lib.hasPrefix "O=" f
          || f == "modules"
          || f == "src")
      ) (kernel.makeFlags or [ ]) ++ [
        "O=${build}"
        "KDIR=${build}"
        "M=$(PWD)"
        "INSTALL_MOD_PATH=$(out)"
      ];
      installTargets = [ "modules_install" ];
    }) { };
in
{
  options.programs.omen-space.enable = lib.mkEnableOption "Omen Space";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ omen ];
    services.dbus.packages = [ omen ];
    systemd.packages = [ omen ];
    systemd.services.omen-space-daemon = {
      wantedBy = [ "multi-user.target" ];
      path = with pkgs; [ power-profiles-daemon iproute2 nftables ];
    };
    users.groups.omen-hw = { };
    boot.kernelModules = [ "hp-wmi" "hp-omen-extra" ];
    boot.extraModulePackages = [ driver ];
  };
}
