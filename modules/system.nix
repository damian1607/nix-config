{ config, pkgs, ... }:

{
  # ─── Boot ───
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;

  # Latest kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelParams = [ "nowatchdog" ];
  # NTSYNC for Proton, zenergy for CPU power in MangoHud
  boot.kernelModules = [ "ntsync" "zenergy" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.zenergy ];
  # Boot splash instead of log lines
  boot.plymouth.enable = true;
  boot.consoleLogLevel = 3;
  # amdgpu in initrd, so splash and console use native resolution
  hardware.amdgpu.initrd.enable = true;

  boot.loader.limine = {
    enable = true;
    maxGenerations = 5;
    enableEditor = false;

    # MemTest86+ as boot entry
    additionalFiles."efi/memtest86/mt86plus.efi" = pkgs.memtest86plus.efi;
    extraEntries = ''
      /MemTest86+
        protocol: efi
        path: boot():/efi/memtest86/mt86plus.efi
    '';

    # Tokyo Night
    style = {
      wallpapers = [];
      backdrop = "1a1b26";
      interface = {
        branding = "NixOS";
        brandingColor = "bb9af7";
        helpColor = "7aa2f7";
        helpColorBright = "8db0ff";
      };
      graphicalTerminal = {
        foreground = "c0caf5";
        background = "ff1a1b26";
        brightForeground = "c0caf5";
        brightBackground = "ff24283b";
        palette = "15161e;f7768e;9ece6a;e0af68;7aa2f7;bb9af7;7dcfff;a9b1d6";
        brightPalette = "414868;ff899d;9fe044;faba4a;8db0ff;c7a9ff;a4daff;c0caf5";
      };
    };
  };

  # ─── Network, time and locale ───
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Homelab AdGuard first, public fallback while it is down
  networking.nameservers = [ "192.168.2.24" "1.1.1.1" ];
  networking.resolvconf.extraOptions = [ "timeout:1" ];

  time.timeZone = "Europe/Berlin";

  # English UI with German formats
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

  # Keyboard layout (niri sets its own in input.kdl)
  services.xserver.xkb.layout = "de";
  console.keyMap = "de";

  # Bigger console font, set early in boot
  console.earlySetup = true;
  console.font = "ter-v28b";
  console.packages = [ pkgs.terminus_font ];

  # ─── User ───
  # User packages live in apps.nix
  users.users."damian" = {
    isNormalUser = true;
    description = "Damian";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;
  };

  # /etc/nixos belongs to me, so git and nh work without sudo
  systemd.tmpfiles.rules = [ "Z /etc/nixos - damian users -" ];

  # Enable fish shell
  programs.fish.enable = true;

  # Ctrl+R history search and Ctrl+T file search via fzf
  programs.fzf.keybindings = true;

  # Nerd Font icons, desktop notification when a command runs longer than 60s
  programs.starship = {
    enable = true;
    presets = [ "nerd-font-symbols" ];
    settings.cmd_duration = {
      min_time_to_notify = 60000;
      show_notifications = true;
    };
  };

  # nvim as default editor (also for sudo -e)
  environment.variables.EDITOR = "nvim";

  # ─── System housekeeping ───
  zramSwap.enable = true;
  services.fstrim.enable = true;

  # CachyOS system tuning
  cachyos.settings = {
    enable = true;
    sysctl.enable = true;
    thp.enable = true;
    serviceManager.enable = true;
    oomd.enable = true;
    watchdogBlacklist.enable = true;
    coredump.enable = true;
  };

  # Firmware updates for SSD, mainboard and peripherals
  services.fwupd.enable = true;

  # Keep system logs small
  services.journald.settings.Journal.SystemMaxUse = "500M";

  # ─── Hardware ───
  # Wooting keyboard: installs Wootility and the udev rules for device access
  hardware.wooting.enable = true;
  # ATK mouse udev rules
  services.udev.extraRules = ''KERNEL=="hidraw*", ATTRS{idVendor}=="373b", MODE="0660", GROUP="users"'';

  # ─── Audio ───
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
}
