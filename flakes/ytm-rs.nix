{ pkgs, lib, inputs, ... }:

let
  runtimeLibs = with pkgs; [
    wayland libxkbcommon libGL vulkan-loader
    libayatana-appindicator gtk3 webkitgtk_4_1
    libx11 libxcursor libxi libxrandr
  ];

  ytm-rs = pkgs.rustPlatform.buildRustPackage {
    pname = "ytm-rs";
    version = "git";
    src = inputs.ytm-rs;
    cargoLock.lockFile = "${inputs.ytm-rs}/Cargo.lock";

    # Upstream's test suite includes DNS-lookup tests that can't pass in the
    # sandboxed (network-less) build environment.
    doCheck = false;

    nativeBuildInputs = with pkgs; [ pkg-config makeWrapper ];
    buildInputs = with pkgs; [
      openssl alsa-lib gtk3 webkitgtk_4_1
      xdotool libayatana-appindicator dbus
      sqlite
    ];

    postInstall = ''
      install -Dm644 ${inputs.ytm-rs}/linux/ytm-rs.desktop \
        $out/share/applications/ytm-rs.desktop
    '';

    postFixup = ''
      wrapProgram $out/bin/ytm-rs \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
        --prefix PATH : ${lib.makeBinPath [ pkgs.yt-dlp pkgs.nodejs ]}
    '';
  };
in
{
  environment.systemPackages = [ ytm-rs ];
}
