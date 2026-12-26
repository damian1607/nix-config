{ pkgs, ... }:

{

  # Lightweight screen-recorder
  programs.gpu-screen-recorder.ui.enable = true;

  # JDK for java development
  programs.java = {
    enable = true;
    package = pkgs.jdk25;
  };

  # Terminal file manager with previews
  programs.yazi.enable = true;

  environment.systemPackages = with pkgs; [
    # Terminal and CLI
    ghostty
    fastfetch
    wl-clipboard  # clipboard access for nvim under Wayland
    eza
    bat

    # Files and media
    nautilus
    resources
    file-roller
    ffmpegthumbnailer
    baobab
    loupe
    celluloid
    papers
    parabolic
    upscaler

    # Audio
    pwvucontrol
    easyeffects

    # Editor
    vscodium
  ];

  # Only for my user
  users.users."damian".packages = with pkgs; [
    spotifast
    plex-desktop
  ];
}
