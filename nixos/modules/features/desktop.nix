{ self, ... }: {
  flake.nixosModules.desktop =
    {
      pkgs,
      lib,
      ...
    }:
    {
      imports = [
        self.nixosModules.pipewire
        self.nixosModules.noctalia
        self.nixosModules.desktop-niri
        self.nixosModules.swayidle
      ];

      options.desktop = {
        configNiri.enable = lib.mkEnableOption "the Niri config (niri + noctalia bar + dotfiles)";
      };

      config = {
        services.xserver.enable = true;
        services.gvfs.enable = true;

        services.greetd = {
          enable = true;
          useTextGreeter = true;
          settings = {
            default_session = {
              user = "greeter";
              command = "${lib.getExe pkgs.tuigreet} --config ${../user/dots/tuigreet/config.toml}";
            };
          };
        };

        console.colors = [
          "181616"
          "c4746e"
          "8a9a7b"
          "c4b28a"
          "8ba4b0"
          "a292a3"
          "8ea4a2"
          "c8c093"
          "a6a69c"
          "e46876"
          "87a987"
          "e6c384"
          "7fb4ca"
          "938aa9"
          "7aa89f"
          "c5c9c5"
        ];

        security.pam.services.greetd.enableGnomeKeyring = true;

        services.xserver.xkb = {
          layout = "us";
          variant = "";
        };

        programs.dconf = {
          enable = true;
          profiles.user.databases = [
            {
              settings = {
                "org/gnome/desktop/interface" = {
                  color-scheme = "prefer-dark";
                };
              };
            }
          ];
        };

        environment.variables = {
          XCURSOR_THEME = "Bibata-Modern-Ice";
          XCURSOR_SIZE = "28";
        };

        environment.systemPackages = [
          pkgs.bibata-cursors
        ];

        fonts.packages = with pkgs; [
          nerd-fonts.commit-mono
          ubuntu-sans
          atkinson-hyperlegible-next
        ];

        fonts.fontconfig.defaultFonts = {
          serif = [ "Ubuntu Sans" ];
          sansSerif = [ "Ubuntu Sans" ];
          monospace = [ "CommitMono Nerd Font Mono" ];
        };
      };
    };
}
