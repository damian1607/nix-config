{ pkgs, ... }:

{
  # Steam also enables hardware.graphics (incl. 32-bit)
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    extraCompatPackages = [ pkgs.proton-cachyos-bin ];
    package = pkgs.steam.override {
      extraEnv = {
        PROTON_ENABLE_WAYLAND = "1";
        PROTON_FSR4_UPGRADE = "1";
        MANGOHUD = "1";
      };
    };
  };

  # gamescope for custom resolutions (launch option)
  programs.gamescope.enable = true;

  # sched_ext scheduler tuned for gaming latency (made for the Steam Deck)
  services.scx-loader = {
    enable = true;
    config = {
      default_sched = "scx_lavd";
      default_mode = "Gaming";
    };
  };

  # Same Proton-CachyOS build for Heroic
  systemd.user.tmpfiles.rules = [
    "L+ %h/.config/heroic/tools/proton/Proton-CachyOS - - - - ${pkgs.proton-cachyos-bin.steamcompattool}"
  ];

  # German keyboard layout inside gamescope (it defaults to US)
  environment.sessionVariables.XKB_DEFAULT_LAYOUT = "de";

  environment.systemPackages = with pkgs; [
    mangohud
    prismlauncher
    heroic
    # No idle lock while audio plays (e.g. gaming with a controller)
    wayland-pipewire-idle-inhibit
  ];
}
