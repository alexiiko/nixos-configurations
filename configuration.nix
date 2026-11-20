{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./sddm.nix
  ];

  ################################################
  # Bootloader
  ################################################
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  ################################################
  # Power & Thermal Management
  ################################################
  services.thermald.enable = true;
  boot.kernel.sysctl."kernel.nmi_watchdog" = 0;

  boot.kernelParams = [ "pcie_aspm=force" ];
  # iwlwifi options: see boot.extraModprobeConfig below

  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
      CPU_BOOST_ON_AC = 1;
      CPU_BOOST_ON_BAT = 0;
      CPU_HWP_DYN_BOOST_ON_AC = 1;
      CPU_HWP_DYN_BOOST_ON_BAT = 0;
      CPU_MIN_PERF_ON_BAT = 0;
      CPU_MAX_PERF_ON_BAT = 50;   # 30 made the laptop sluggish unplugged
      PLATFORM_PROFILE_ON_AC = "balanced";
      PLATFORM_PROFILE_ON_BAT = "low-power";
      INTEL_GPU_MIN_FREQ_ON_BAT = 100;
      INTEL_GPU_MAX_FREQ_ON_BAT = 800;
      WIFI_PWR_ON_BAT = "on";
      SOUND_POWER_SAVE_ON_BAT = 1;
      SOUND_POWER_SAVE_CONTROLLER = "Y";
      USB_AUTOSUSPEND = 1;
      USB_EXCLUDE_BTUSB = 1;      # autosuspend drops the headset (HFP/SCO) link mid-call
      RUNTIME_PM_ON_BAT = "auto";
      PCIE_ASPM_ON_BAT = "powersupersave";
    };
  };

  services.power-profiles-daemon.enable = false;

  # Fan/thermal profile switch for the dashboard. platform_profile is root-only,
  # so a fixed, argument-validated helper (in systemPackages below) is allowed
  # through sudo without a password. TLP still applies its own profile on
  # AC/battery changes.
  security.sudo.extraRules = [{
    users = [ "alex" ];
    commands = [{ command = "/run/current-system/sw/bin/set-power-mode"; options = [ "NOPASSWD" ]; }];
  }];

  # The power button never shuts the machine down: shutdown goes through the
  # sidebar's power menu (or `systemctl poweroff`). A ~4 s hold still cuts
  # power in firmware — that is below the OS and cannot be disabled here.
  # Pressing it while off still boots normally.
  services.logind.settings.Login = {
    HandlePowerKey = "suspend";
    HandlePowerKeyLongPress = "ignore";
  };

  # Fingerprint reader (Egis ETU905A80-E, 1c7a:05a1). Enrol once with
  # `fprintd-enroll`; then sudo/login/hyprlock accept a finger.
  services.fprintd.enable = true;

  # Compressed swap in RAM. There was no swap at all, so under memory
  # pressure apps got killed instead of idle pages being compressed.
  zramSwap = {
    enable = true;
    memoryMax = 2 * 1024 * 1024 * 1024;   # 2 GB
  };

  # Battery/AC state over D-Bus; the quickshell battery widget reads this.
  services.upower.enable = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{power/control}="auto"
    ACTION=="add", SUBSYSTEM=="pci", ATTR{power/control}="auto"
    # Intel Bluetooth stays awake: suspended, the AirPods' call link (SCO) fails
    # and PipeWire falls back from headset to A2DP mid-call
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="8087", ATTR{idProduct}=="0033", ATTR{power/control}="on"
  '';

  boot.extraModprobeConfig = ''
    options snd_hda_intel power_save=1 power_save_controller=Y
    options iwlwifi power_save=1 power_level=5
  '';

  ################################################
  # Networking
  ################################################
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Spotify Connect (Soloist) listens on a random high TCP port advertised
  # via mDNS, and the default deny was dropping every device handshake.
  # Open the ephemeral range it binds from plus mDNS so LAN devices can
  # reach it; the wifi interface itself stays untrusted.
  networking.firewall = {
    allowedTCPPortRanges = [ { from = 32768; to = 60999; } ];
    allowedUDPPorts = [ 5353 ];
  };

  ################################################
  # Localization
  ################################################
  time.timeZone = "Europe/Berlin";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  # Keyboard
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };
  console.keyMap = "de";

  ################################################
  # Automatic Updates (flakes)
  ################################################
  system.autoUpgrade = {
    enable = true;
    flake = "/home/alex/Programming/nixos-config";
    flags = [
      "--update-input"
      "nixpkgs"
    ];
    # 1st and 15th of the month at 03:00; `persistent` runs a missed slot
    # at the next boot, so a laptop that was off still gets it.
    dates = "*-*-01,15 03:00";
    persistent = true;
    randomizedDelaySec = "45min";
  };

  # The upgrade runs as root against a repo owned by alex. libgit2 refuses
  # that ("not owned by current user") unless the path is marked safe, which
  # is why the timer fired for weeks without ever upgrading anything.
  programs.git = {
    enable = true;
    config.safe.directory = [ "/home/alex/Programming/nixos-config" ];
  };
  # `--update-input` rewrites flake.lock as root; hand it back so alex can
  # still commit and update it afterwards.
  systemd.services.nixos-upgrade.serviceConfig.ExecStopPost =
    "${pkgs.coreutils}/bin/chown alex:users /home/alex/Programming/nixos-config/flake.lock";

  ################################################
  # Fonts
  ################################################
  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      nerd-fonts.jetbrains-mono
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        sansSerif = [ "Noto Sans" ];
        serif = [ "Noto Serif" ];
        monospace = [ "JetBrainsMono Nerd Font" ];
      };
    };
  };

  ################################################
  # User
  ################################################
  users.users.alex = {
    isNormalUser = true;
    description = "Alexander Moseliani";
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "docker"
      "lp"
      "scanner"
      "input"
      "ydotool"
    ];
    shell = pkgs.zsh;
  };

  ################################################
  # Nix
  ################################################
  nixpkgs.config.allowUnfreePredicate = _: true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Old generations pile up with every rebuild (152 had accumulated, 175 GB
  # of store). Weekly: drop generations older than 14 days and everything
  # only they referenced. Identical files in the store are hard-linked.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    persistent = true;               # catch up after the laptop was off
    options = "--delete-older-than 7d";
  };
  nix.settings.auto-optimise-store = true;

  ################################################
  # Desktop Environment
  ################################################
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  services.displayManager = {
    sddm = {
      enable = true;
      wayland.enable = true;
    };
    defaultSession = "hyprland";
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config.common.default = [ "hyprland" "gtk" ];
  };

  ################################################
  # Shell
  ################################################
  programs.zsh.enable = true;

  ################################################
  # Audio
  ################################################
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    # AirPods in calls: the mSBC headset link drops after a few seconds on
    # this Intel chip (SCO errors, mic and voice cut). CVSD holds; it sounds
    # like a phone call, which is all the headset profile can do anyway.
    wireplumber.extraConfig."51-bluez-no-msbc"."monitor.bluez.properties" = {
      "bluez5.enable-msbc" = false;
    };
  };

  ################################################
  # Printing & Scanning
  ################################################
  services.printing = {
    enable = true;
    drivers = with pkgs; [ hplip ];
    # cups-browsed's auto-created queue lost the printer's address after a
    # while ("No destination host name supplied by cups-browsed") and stopped
    # the queue. A fixed driverless queue below replaces it.
    browsed.enable = false;
  };

  # HP DeskJet 4100 over IPP Everywhere (driverless), addressed by its
  # mDNS name so a new DHCP address doesn't matter.
  hardware.printers = {
    ensurePrinters = [{
      name = "HP_DeskJet_4100";
      description = "HP DeskJet 4100";
      deviceUri = "ipp://HP5081400B2F83.local/ipp/print";
      model = "everywhere";
      ppdOptions.PageSize = "A4";
    }];
    ensureDefaultPrinter = "HP_DeskJet_4100";
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  hardware.sane = {
    enable = true;
    extraBackends = [ pkgs.hplip ];
  };

  ################################################
  # Bluetooth
  ################################################
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  ################################################
  # System packages
  ################################################
  environment.systemPackages = with pkgs; [
    bibata-cursors     # the greeter runs as the sddm user and needs it system-wide
    bluez
    system-config-printer   # GUI to manage printers and their default options
    bluez-tools
    blueman
    git
    wget
    curl

    # see the sudo rule under Power & Thermal Management
    (writeShellScriptBin "set-power-mode" ''
      set -eu
      f=/sys/firmware/acpi/platform_profile
      case " $(cat "$f"_choices) " in
        *" $1 "*) printf '%s' "$1" > "$f" ;;
        *) echo "invalid mode: $1 (choices: $(cat "$f"_choices))" >&2; exit 2 ;;
      esac
    '')
  ];

  ################################################
  # Theming & Compatibility
  ################################################
  programs.gdk-pixbuf.modulePackages = [ pkgs.librsvg ];

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      stdenv.cc.cc.lib
      zlib
      openssl
      libgcc
      libxcrypt-legacy
      libinput
      networkmanager
      libayatana-appindicator
      gtk3
      glib
      webkitgtk_4_1
      mesa
      libGL
      libGLU
      egl-wayland
      wayland
      libxkbcommon
      gst_all_1.gstreamer
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gst-plugins-bad
    ];
  };

  ################################################
  # Virtualisation & Extras
  ################################################
  # Input synthesis daemon; the pen-button script uses it to emit right-clicks.
  programs.ydotool.enable = true;

  # Screen locker. The module wires PAM; without it hyprlock cannot
  # authenticate and you would be locked out.
  programs.hyprlock.enable = true;

  # Open WebUI as a background service: http://localhost:2020. Listens on
  # localhost only, so it is not reachable from the network.
  # Open WebUI as a background service: http://localhost:2020. Listens on
  # localhost only, so it is not reachable from the network.
  # ENABLE_USER_WEBHOOKS: notification targets in the web UI (chat.finished).
  # ENABLE_LOCAL_WEB_FETCH: lets those webhooks hit 127.0.0.1 (the local
  # notify bridge); safe here since the service is localhost-only.
  # open-webui retired in favour of Claude Desktop. Kept configured but off;
  # its dependency chain (ddgs/primp/chromadb) was also the only thing
  # blocking `nix flake update`.
  services.open-webui = {
    enable = false;
    host = "127.0.0.1";
    port = 2020;
    environment = {
      ENABLE_USER_WEBHOOKS = "true";
      ENABLE_LOCAL_WEB_FETCH = "true";
    };
  };

  # Daemon starts on first use via socket activation, not at boot.
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  # Flatpak + flathub apps. The module wires portals, fuse and the export
  # dirs; remotes and app installs stay manual (`flatpak install flathub …`).
  services.flatpak.enable = true;

  services.udisks2.enable = true;
  services.gvfs.enable = true;

  programs.chromium.enable = true;

  hardware.graphics.enable = true;
  # VA-API (iHD) + oneVPL: video decode on the GPU instead of the CPU
  hardware.graphics.extraPackages = with pkgs; [ intel-media-driver vpl-gpu-rt ];
  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  services.gnome.gnome-keyring.enable = true;

  ################################################
  # System
  ################################################
  hardware.enableAllFirmware = true;
  system.stateVersion = "26.05";
}
