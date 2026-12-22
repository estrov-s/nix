
{ pkgs }:

let
  system = pkgs.stdenv.hostPlatform.system;

  sunbirdInstaller = pkgs.writeShellApplication {
    name = "sunbird-install";

    runtimeInputs = [
      pkgs.curl
      pkgs.brotli
    ];

    text = ''
      installer="$(mktemp)"
      trap 'rm -f "$installer"' EXIT

      echo "Downloading official Sunbird installer..."

      curl -fsSL \
        https://assets.sunbird.tools/plugins/install-discord.sh \
        -o "$installer"

      echo "Running Sunbird installer..."
      sh "$installer" "$@"
    '';
  };

  sunbird = pkgs.writeShellApplication {
    name = "sunbird";

    text = ''
      launcher="$HOME/.local/bin/sunbird"

      if [ ! -x "$launcher" ]; then
        echo "Sunbird is not installed."
        echo "Run: sunbird-install"
        exit 1
      fi

      exec "$launcher" "$@"
    '';
  };

in {
  packages.${system} = {
    inherit sunbird sunbirdInstaller;
  };

  apps.${system}.sunbird = {
    type = "app";
    program = "${sunbird}/bin/sunbird";
  };
}
