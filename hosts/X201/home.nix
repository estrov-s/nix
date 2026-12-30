{ pkgs, ... }:

{
  # This host runs on the common baselines from home/configs.nix (mako,
  # river). To customise one here, add a plain entry pointing at
  # hosts/X201/configs/<app> — a plain definition beats the common
  # mkDefault:
  #   xdg.configFile."<app>" = {
  #     source = ./configs/<app>;
  #     recursive = true;
  #   };
  # and to drop a common app this host doesn't use:
  #   xdg.configFile."mako".enable = false;

  # Mirrors VICTUS; the prefs in home/common.nix apply here too.
  programs.librewolf.enable = true;

  # User apps for this host (were environment.systemPackages).
  home.packages = with pkgs; [
    cmatrix
    sublime4
    (python3.withPackages (ps: [ ps.requests ]))
  ];
}