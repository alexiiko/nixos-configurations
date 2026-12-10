{ pkgs, ... }:

let
  # Spotifast, a native Spotify client (Rust), same author as ZapFast and
  # pinned the same way. To update: bump `version` and the hash from
  # upstream's checksums.txt.
  version = "0.18.0";
  appimage = pkgs.fetchurl {
    url = "https://github.com/crmne/spotifast/releases/download/v${version}/spotifast-${version}-x86_64.AppImage";
    hash = "sha256-UH9rAbU0eqsDwRthc2VBReaRD+hiRDN+29JXEowCNKs=";
  };
  spotifast = pkgs.writeShellScriptBin "spotifast" ''
    exec ${pkgs.appimage-run}/bin/appimage-run ${appimage} "$@"
  '';
in
{
  home.packages = [ spotifast ];
}
