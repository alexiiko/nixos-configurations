{ pkgs, ... }:

{
  # Wallpapers live next to this file. The `theme` command links the one for
  # the active mode to ~/.config/theme/wallpaper and restarts swaybg, so the
  # background follows light/dark (manual toggle and the 06:00/20:00 switch).
  # vision-board.jpg is an alternative, not wired to a mode.
  xdg.configFile."theme/wallpapers".source = ./wallpapers;

  # A service, not an exec from Hyprland or `theme`: theme-auto is a oneshot
  # unit, and systemd kills whatever it spawned as soon as it finishes.
  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper";
      PartOf = [ "graphical-session.target" ];
      StartLimitIntervalSec = 0;   # quick theme toggling must not trip the limit
    };
    Install.WantedBy = [ "graphical-session.target" ];
    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg -i %h/.config/theme/wallpaper -m fill";
      Restart = "on-failure";
      RestartSec = 1;
    };
  };
}
