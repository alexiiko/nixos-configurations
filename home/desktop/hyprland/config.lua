-- Hyprland config (Lua, Hyprland >= 0.57). Loaded by Home Manager through
-- wayland.windowManager.hyprland.extraLuaFiles, see default.nix.
-- API reference: share/hypr/stubs/hl.meta.lua in the hyprland package.

local scripts     = os.getenv("HOME") .. "/Programming/nixos-config/home/desktop/hyprland/"
local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "qs ipc call launcher toggle"
local mainMod     = "SUPER"

------------------
---- MONITORS ----
------------------

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("qs")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd(scripts .. "pen-palm-reject.sh")
    hl.exec_cmd(scripts .. "pen-button-rightclick.sh")
    hl.exec_cmd(scripts .. "launch-entry.sh whatsapp")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("NIXOS_OZONE_WL", "1")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 5,
        border_size = 2,
        col = {
            active_border   = "rgba(000000ff)",
            inactive_border = "rgba(00000000)",
        },
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    cursor = {
        no_hardware_cursors = false,
        hide_on_key_press   = true,
    },

    decoration = {
        rounding         = 10,
        rounding_power   = 2,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        -- frosted-glass backdrop for the translucent quickshell panels
        blur = {
            enabled           = true,
            size              = 8,
            passes            = 3,
            new_optimizations = false,
            ignore_opacity    = true,
        },

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },
    },

    animations = { enabled = true },

    dwindle = { preserve_split = true },
    master  = { new_status = "master" },

    -- X apps (ONLYOFFICE) render at native resolution instead of being upscaled
    -- and blurred; they handle their own scaling (see desktop-entries.nix)
    xwayland = { force_zero_scaling = true },

    -- Do not switch the panel to HDR for fullscreen windows (browser video):
    -- each switch is a full modeset, the screen goes black for seconds.
    render = { cm_auto_hdr = 0 },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },

    input = {
        kb_layout    = "de",
        kb_options   = "",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            clickfinger_behavior = true,
            disable_while_typing = true,
            tap_and_drag         = true,
            drag_lock            = false,
        },
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---------------------
---- KEYBINDINGS ----
---------------------

local function bind(keys, dispatcher, opts) hl.bind(mainMod .. " + " .. keys, dispatcher, opts) end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

bind("Return", exec(terminal))
bind("Q", hl.dsp.window.close())
bind("Udiaeresis", exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
bind("E", exec(fileManager))
bind("SHIFT + V", hl.dsp.window.float({ action = "toggle" }))   -- Super+V is workspace 4
bind("SPACE", exec(menu))
bind("P", hl.dsp.window.pseudo())
bind("T", hl.dsp.layout("togglesplit"))

-- Focus: vim keys and arrows do the same
for _, k in ipairs({ { "H", "left" }, { "J", "down" }, { "K", "up" }, { "L", "right" } }) do
    bind(k[1], hl.dsp.focus({ direction = k[2] }))
    bind(k[2], hl.dsp.focus({ direction = k[2] }))
end

-- Workspaces 1-10 (0 is 10); move the window along with SHIFT
for i = 1, 10 do
    local key = i % 10
    bind(key,              hl.dsp.focus({ workspace = i }))
    bind("SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Workspaces 1-4 on the bottom-left row, next to the modifier
for i, key in ipairs({ "Y", "X", "C", "V" }) do
    bind(key, hl.dsp.focus({ workspace = i }))
end

bind("S", exec(scripts .. "special-stack.sh magic"))
hl.bind("SHIFT + ALT + S", hl.dsp.window.move({ workspace = "special:magic", follow = false }))
hl.bind("SHIFT + ALT + A", hl.dsp.window.move({ workspace = 1 }))   -- pull a window back out of magic
-- Toggle WhatsApp (ZapFast) / Life OS; starts the app first if it is not running.
bind("SHIFT + W", exec(scripts .. "toggle-app.sh zapfast whatsapp"))
bind("SHIFT + L", exec(scripts .. "toggle-app.sh life-os life-os"))
bind("TAB",         hl.dsp.focus({ workspace = "e+1" }))
bind("SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }))

-- Resize and swap
for _, d in ipairs({ { "left", -10, 0 }, { "right", 10, 0 }, { "up", 0, -10 }, { "down", 0, 10 } }) do
    bind("SHIFT + " .. d[1], hl.dsp.window.resize({ x = d[2], y = d[3], relative = true }))
    bind("CTRL + " .. d[1],  hl.dsp.window.swap({ direction = d[1] }))
end

bind("F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

bind("SHIFT + S",              exec(scripts .. "screenshot.sh"))
bind("SHIFT + CTRL + ALT + S", exec(scripts .. "startup.sh"))
-- Type a fixed string. -s lets Chromium-based apps apply the virtual
-- keymap before keys arrive, -d keeps them from outrunning it.
bind("CTRL + SHIFT + A", exec("wtype -s 300 -d 45 -- yi57ikew"))
-- Flip the display (and pen/touch) 180 degrees and back
bind("SHIFT + R", exec(scripts .. "rotate-screen.sh"))
-- Light/dark theme toggle (runtime state, publishes via the portal)
bind("SHIFT + D", exec("theme toggle"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
bind("mouse:272", hl.dsp.window.drag(),   { mouse = true })
bind("mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Media and brightness keys, also on the lock screen
local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume",  exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), held)
hl.bind("XF86AudioLowerVolume",  exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      held)
hl.bind("XF86AudioMute",         exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     held)
hl.bind("XF86AudioMicMute",      exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   held)
hl.bind("XF86MonBrightnessUp",   exec("brightnessctl -e4 -n2 set 5%+"),                  held)
hl.bind("XF86MonBrightnessDown", exec("brightnessctl -e4 -n2 set 5%-"),                  held)

-- power key suspends; logind ignores it entirely (incl. long press), so
-- it can never shut the machine down — that is the sidebar power menu
hl.bind("XF86PowerOff", exec("systemctl suspend"), { locked = true })

-- single tap on the earbuds: instant toggle against Soloist — playerctl
-- targets whichever MPRIS player is first, which is not what plays
local soloistToggle = "sh -c 'soloist ctl now --json | grep -q status.:.playing && soloist ctl pause || soloist ctl play'"
hl.bind("XF86AudioNext",  exec("soloist ctl next"),            { locked = true })
hl.bind("XF86AudioPause", exec(soloistToggle),                { locked = true })
hl.bind("XF86AudioPlay",  exec(soloistToggle),                { locked = true })
hl.bind("XF86AudioPrev",  exec(scripts .. "soloist-prev.sh"), { locked = true })

--------------------------------
---- WINDOWS AND LAYERS ----
--------------------------------

hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })

-- fix XWayland drag issues
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- WhatsApp (ZapFast), Spotifast and Life OS live on their own special workspaces;
-- the sidebar and the keybinds toggle them. `silent` so they do not steal focus.
hl.window_rule({ name = "zapfast",   match = { class = "^zapfast$" },   workspace = "special:whatsapp silent" })
hl.window_rule({ name = "spotifast", match = { class = "^spotifast$" }, workspace = "special:spotify silent" })
hl.window_rule({ name = "life-os",   match = { class = "^life-os$" },   workspace = "special:life-os silent" })

-- Layer surfaces need their own blur rule — decoration.blur only covers
-- regular windows. This is what makes the quickshell panels frosted glass.
hl.layer_rule({ name = "quickshell-blur", match = { namespace = "quickshell" }, blur = true, ignore_alpha = 0.2 })
