{ osConfig, ... }:

{
  imports = [
    ./settings.nix
    ./keybinds.nix
    ./window-rules.nix
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "hyprlang";
    package = osConfig.programs.hyprland.package;   # the pinned 0.56.2
    portalPackage = osConfig.programs.hyprland.portalPackage;
  };
}
