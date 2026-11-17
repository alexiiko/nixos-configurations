{ pkgs, ... }:

let
  # Quest (Electron, quest-hour accountability tool). Upstream
  # (github.com/steenfatt/quest-releases) only publishes macOS builds and the
  # 141 MB Linux AppImage is over GitHub's 100 MB file cap, so like Helium it
  # is picked up from ~/Applications: drop a new Quest-*.AppImage there and
  # delete the old one (newest version wins). Unlike other Electron apps here,
  # Quest refuses --no-sandbox and runs with the Chromium sandbox as is.
  quest = pkgs.writeShellScriptBin "quest" ''
    app=$(ls -1 "$HOME"/Applications/Quest-*.AppImage 2>/dev/null | sort -V | tail -n1)
    [ -n "$app" ] || { echo "no Quest-*.AppImage in ~/Applications" >&2; exit 1; }
    exec ${pkgs.appimage-run}/bin/appimage-run "$app" "$@"
  '';
in
{
  home.packages = [ quest ];
}
