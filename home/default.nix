{ inputs, ... }:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    overwriteBackup = true;

    users.damian = {
      imports = [
        inputs.zen-browser.homeModules.default
        ./desktop.nix
        ./neovim.nix
        ./vesktop.nix
        ./zen.nix
      ];

      programs.git = {
        enable = true;
        settings = {
          user.name = "damian1607";
          user.email = "damianchw@proton.me";
          pull.rebase = true;
        };
        # Sign commits with SSH key so GitHub shows them as verified
        signing = {
          format = "ssh";
          key = "/home/damian/.ssh/id_ed25519.pub";
          signByDefault = true;
        };
      };

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings.homelab = {
          hostname = "192.168.2.24";
          user = "damian";
          forwardAgent = true;
        };
      };

      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = true;
      };

      # tldr pages, cache updates itself
      programs.tealdeer = {
        enable = true;
        settings.updates.auto_update = true;
      };

      home.stateVersion = "26.05";
    };
  };
}
