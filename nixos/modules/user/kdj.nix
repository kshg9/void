{
  inputs,
  self,
  ...
}:
{
  flake.nixosModules.userKdj =
    { pkgs, config, ... }:
    let
      user = "kdj";
      inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) unisw;
      llmPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      imports = [
        (self.userBase user)
      ];

      users.users.${user} = {
        hashedPasswordFile = "/persist/passwords/${user}";
        extraGroups = [
          "wheel"
          "networkmanager"
          "libvirtd"
          "incus-admin"
          "kvm"
          "lp"
          "lpadmin"
        ];
      };

      sops.secrets.wallhaven_api = { };
      sops.templates."wallhaven.toml" = {
        owner = user;
        content = ''
          [plugin_settings."noctalia/wallhaven"]
          api_key = "${config.sops.placeholder.wallhaven_api}"
        '';
      };

      hjem.users.${user} = {
        imports = [
          self.hjemModules.gtk
          self.hjemModules.isolate-apps
        ];

        programs.noctalia.settings.include.files = [
          config.sops.templates."wallhaven.toml".path
        ];

        packages = with pkgs; [
          # AI agents
          llmPkgs.pi
          llmPkgs.dsh
          llmPkgs.herdr
          llmPkgs.opencode2
          unisw

          bubblewrap
          nodejs
          pnpm
          python3

          yt-dlp
          ddgr
          qbittorrent
          rclone
          gh

          # dev
          uv
          tmux
          zk
          zeal
          jujutsu
          vscodium-fhs

          # CLI tools & utils
          socat
          treefmt
          shfmt

          # Apps
          sioyek
          thunderbird-bin
          libreoffice

          # Misc
          krita
          blender
          godot
        ];
      };
    };
}
