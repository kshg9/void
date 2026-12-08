{
  inputs,
  self,
  config,
  ...
}:
{
  flake.nixosConfigurations.uriel = config.flake.lib.mkHost {
    module = self.nixosModules.hostUriel;
  };

  flake.nixosModules.hostUriel =
    {
      pkgs,
      lib,
      ...
    }:
    {
      imports = [
        self.nixosModules.base
        self.nixosModules.nixpkgsConfig
        self.nixosModules.general
        self.nixosModules.desktop
        self.nixosModules.nixTools
        self.nixosModules.impermanence
        self.nixosModules.keyd
        self.nixosModules.printer
        self.nixosModules.cachix
        self.nixosModules.sops
        self.nixosModules.searx
        self.nixosModules.extras
        self.nixosModules.tailscale
        self.nixosModules.qemu
        self.nixosModules.xdg

        # Per-user Hjem profile.
        self.nixosModules.userKdj
        self.nixosModules.userYjh

        # Neovim with its plugins, language servers and grammars from Nix.
        self.nixosModules.neovim

        self.nixosModules.inference

        inputs.disko.nixosModules.disko
        self.diskoConfigurations.uriel

        inputs.nixos-hardware.nixosModules.lenovo-ideapad-15ach6
      ];

      extras = {
        container.enable = true;
        devel.enable = true;
        lanzaboote.enable = true;
        nvidia.enable = true;
      };

      desktop.configNiri.enable = true;
      services.fstrim.enable = true;

      services.upower = {
        usePercentageForPolicy = true;
        percentageLow = 20;
        percentageCritical = 10;
        percentageAction = 3;
        criticalPowerAction = "Hibernate";
      };

      programs.xppen = {
        enable = true;
        package = pkgs.xppen_4;
      };

      services.logind.settings = {
        Login = {
          HandleLidSwitch = "suspend-then-hibernate";
          HandleLidSwitchExternalPower = "suspend";
          HandlePowerKey = "suspend";
        };
      };

      systemd.sleep.settings = {
        Sleep = {
          HibernateDelaySec = "15m";
        };
      };

      boot.loader.systemd-boot.enable = lib.mkDefault true;
      boot.loader.efi.canTouchEfiVariables = true;

      boot.kernelPackages = pkgs.linuxPackages_latest;

      boot.tmp.useTmpfs = true;
      boot.plymouth.enable = true;
      boot.consoleLogLevel = 3;

      boot.kernelParams = [
        "quiet"
        "systemd.show_status=auto"
        "rd.systemd.show_status=auto"
        "zswap.enabled=1"
        "zswap.compressor=zstd"
        "zswap.zpool=zsmalloc"
        "zswap.max_pool_percent=20"
      ];

      systemd.settings.Manager.ShowStatus = "auto";

      networking.hostName = "uriel";
      networking.networkmanager.enable = true;

      sops.defaultSopsFile = ./../../../secrets/uriel.yaml;
      sops.secrets.github_ssh_private_key.owner = "kdj";
      sops.secrets.github_ssh_pubkey.owner = "kdj";
      sops.secrets.vcs_ssh_private_key.owner = "kdj";
      sops.secrets.vcs_ssh_pubkey.owner = "kdj";

      system.stateVersion = "26.05";
    };
}
