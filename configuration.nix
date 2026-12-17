{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./modules/system.nix
    ./modules/desktop.nix
    ./modules/gaming.nix
    ./modules/apps.nix
    ./home
  ];

  # ─── Nix ───
  nixpkgs.config.allowUnfree = true;

  # Enable flakes and the new nix CLI
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Bigger download buffer for large updates, no "Git tree is dirty" warning
  nix.settings.download-buffer-size = 524288000;
  nix.settings.warn-dirty = false;

  # No channels, nixpkgs comes from the flake
  nix.channel.enable = false;

  # Deduplicate the Nix store
  nix.optimise.automatic = true;

  # nh: nicer nixos-rebuild (also cleans older gens)
  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
    clean = {
      enable = true;
      extraArgs = "--keep-since 14d --keep 5";
    };
  };

  # DO NOT CHANGE THIS VALUE!
  system.stateVersion = "26.05";
}
