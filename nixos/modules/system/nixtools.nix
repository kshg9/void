{ inputs, ... }: {
  flake.nixosModules.nixTools = { pkgs, ... }: {
    programs.direnv = {
      enable = true;
      silent = true;
      loadInNixShell = true;
      nix-direnv.enable = true;
    };

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      allowed-users = [ "@wheel" ];
      trusted-users = [ "root" ];
      require-sigs = true;
      allow-import-from-derivation = false;
      accept-flake-config = false;
      warn-dirty = false;
      auto-optimise-store = true;
      use-xdg-base-directories = true;
      show-trace = true;
      builders-use-substitutes = true;

      max-substitution-jobs = 6;
      http-connections = 12;

      max-jobs = 4;
      cores = 3;

      connect-timeout = 10;
      stalled-download-timeout = 600;
    };

    nix.channel.enable = false;
    nix.registry.nixpkgs.flake = inputs.nixpkgs;

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        zlib
        openssl
        stdenv.cc.cc.lib
      ];
    };

    programs.appimage = {
      enable = true;
      binfmt = true;
    };

    programs.tack.enable = true;

    programs.nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--no-direnv --keep 8 --keep-since 3d";
      };
      flake = "/etc/nixos/void";
    };

    environment.localBinInPath = true;
  };
}
