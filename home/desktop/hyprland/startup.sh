#!/usr/bin/env bash

# ============================================
# Workspace 1 - WhatsApp + Google Calendar
# ============================================
hyprctl dispatch 'hl.dsp.focus({ workspace = 1 })'
hyprctl dispatch 'hl.dsp.exec_cmd("helium --app='\''https://web.whatsapp.com'\''")'
sleep 1.5

hyprctl dispatch 'hl.dsp.focus({ workspace = 1 })'
hyprctl dispatch 'hl.dsp.exec_cmd("helium --app='\''https://calendar.google.com/calendar/u/4/r'\''")'
sleep 1.5

# ============================================
# Workspace 2 - Helium Browser
# ============================================
hyprctl dispatch 'hl.dsp.focus({ workspace = 2 })'
hyprctl dispatch 'hl.dsp.exec_cmd("helium")'
sleep 1.5

# ============================================
# Workspace 3 - Kitty
# ============================================
hyprctl dispatch 'hl.dsp.focus({ workspace = 3 })'
hyprctl dispatch 'hl.dsp.exec_cmd("/etc/profiles/per-user/alex/bin/kitty")'
sleep 1.5

# ============================================
# Workspace 4 - Obsidian
# ============================================
hyprctl dispatch 'hl.dsp.focus({ workspace = 4 })'
hyprctl dispatch 'hl.dsp.exec_cmd("/etc/profiles/per-user/alex/bin/obsidian")'
sleep 1.5

# ============================================
# Workspace 5 - Claude Desktop
# ============================================
hyprctl dispatch 'hl.dsp.focus({ workspace = 5 })'
hyprctl dispatch 'hl.dsp.exec_cmd("/run/current-system/sw/bin/claude-desktop --enable-features=UseOzonePlatform,WaylandWindowDecorations,WaylandFractionalScaleV1 --ozone-platform=wayland --enable-wayland-ime")'
