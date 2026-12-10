{ pkgs, ... }:

{
  home.file.".local/share/icons/hicolor/scalable/apps/notion.svg".source = ../icons/notion.svg;
  home.file.".local/share/icons/hicolor/scalable/apps/spotify.svg".source = ../icons/spotify.svg;
  home.file.".local/share/icons/hicolor/256x256/apps/learnharness.png".source = ../icons/learnharness.png;
  home.file.".local/share/icons/hicolor/512x512/apps/quest.png".source = ../icons/quest.png;

  xdg.desktopEntries = {
    # Deine bestehenden Web-Apps (bleiben unverändert)
    # The entry keeps the name `whatsapp` so launch-entry.sh and the keybinds
    # stay app-agnostic. ZapFast is the native client, pinned in tools/zapfast.nix.
    whatsapp = {
      name = "WhatsApp";
      exec = "zapfast";
      icon = "whatsapp";
      comment = "ZapFast WhatsApp client";
      categories = [ "Network" "InstantMessaging" ];
      terminal = false;
    };

    learnharness = {
      name = "LearnHarness";
      exec = "learnharness %U";
      icon = "learnharness";
      comment = "An agent harness for learning: adaptive teaching, practice, and a persistent knowledge graph";
      categories = [ "Education" ];
      terminal = false;
    };

    quest = {
      name = "Quest";
      exec = "quest %U";
      icon = "quest";
      comment = "A quest-hour accountability tool";
      categories = [ "Office" ];
      terminal = false;
    };

    spotifast = {
      name = "Spotifast";
      exec = "spotifast %u";
      icon = "spotify";
      comment = "A native Spotify client";
      categories = [ "AudioVideo" "Audio" "Player" "Music" ];
      terminal = false;
    };

    google-calendar = {
      name = "Google Calendar";
      exec = "helium --app=https://calendar.google.com/calendar/u/4/r";
      icon = "google-calendar";
      comment = "Google Calendar";
      categories = [ "Network" "InstantMessaging" ];
      terminal = false;
    };

    # Runs through XWayland. Hyprland draws X apps at native resolution
    # (xwayland:force_zero_scaling), so the app scales itself 2x instead of
    # being stretched, which is what made it blurry.
    onlyoffice-desktopeditors = {
      name = "ONLYOFFICE";
      exec = "onlyoffice-desktopeditors --force-scale=2 %U";
      icon = "onlyoffice-desktopeditors";
      comment = "Office suite";
      categories = [ "Office" ];
      terminal = false;
      mimeType = [ "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
                   "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
                   "application/vnd.openxmlformats-officedocument.presentationml.presentation"
                   "application/msword" "application/vnd.ms-excel" "application/vnd.ms-powerpoint"
                   "application/vnd.oasis.opendocument.text" "application/vnd.oasis.opendocument.spreadsheet" ];
    };

    suspend = {
      name = "Energie sparen";
      exec = "suspend";
      icon = "energie-sparen";
      comment = "Laptop in den Ruhezustand versetzen";
      categories = [ "System" ];
      terminal = false;
    };

    reboot = {
      name = "Neustarten";
      exec = "reboot";
      icon = "restart";
      comment = "System neu starten";
      categories = [ "System" ];
      terminal = false;
    };

    shutdown = {
      name = "Herunterfahren";
      exec = "shutdown";
      icon = "shutdown";
      comment = "System herunterfahren";
      categories = [ "System" ];
      terminal = false;
    };

    notion = {
      name = "Notion";
      exec = "helium --app=https://www.notion.so/";
      icon = "notion";
      comment = "Notion – All-in-one workspace";
      categories = [ "Office" ];
      terminal = false;
    };

    antigravity = {
      name = "Antigravity";
      exec = "/etc/profiles/per-user/alex/bin/antigravity-ide";
      icon = "antigravity-ide";
      comment = "Google Antigravity AI Code Editor";
      categories = [ "Development" "IDE" ];
      terminal = false;
      startupNotify = true;
    };

    # Same id as the packaged entry, so this one replaces it. Native Wayland
    # is opt-in, and Chromium does not pick the keyring by itself on Hyprland
    # (without it the stored login cannot be decrypted).
    "com.anthropic.Claude" = {
      name = "Claude";
      exec = "env CLAUDE_USE_WAYLAND=1 CLAUDE_PASSWORD_STORE=gnome-libsecret claude-desktop %U";
      icon = "claude-desktop";
      comment = "Claude Desktop by Anthropic";
      categories = [ "Network" "Office" ];
      mimeType = [ "x-scheme-handler/claude" ];   # login callback
      terminal = false;
      startupNotify = true;
      settings.StartupWMClass = "com.anthropic.Claude";
    };
  };
}
