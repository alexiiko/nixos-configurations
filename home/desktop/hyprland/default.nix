{ osConfig, ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    # Hyprland 0.57 dropped the hyprlang (.conf) format; the config is plain
    # Lua in config.lua, required from the generated hyprland.lua.
    configType = "lua";
    extraLuaFiles.config = ./config.lua;
    package = osConfig.programs.hyprland.package;
    portalPackage = osConfig.programs.hyprland.portalPackage;
  };
}
