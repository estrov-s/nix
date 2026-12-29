{ ... }:

{
  # This host runs on the common baselines from home/configs.nix (mako,
  # river, waybar). To customise one here, add a plain entry pointing at
  # hosts/X201/configs/<app> — a plain definition beats the common
  # mkDefault:
  #   xdg.configFile."waybar" = {
  #     source = ./configs/waybar;
  #     recursive = true;
  #   };
  # and to drop a common app this host doesn't use:
  #   xdg.configFile."mako".enable = false;
}