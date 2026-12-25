{
  flake.nixosModules.devel =
    {
      lib,
      config,
      pkgs,
      ...
    }:
    {
      config = lib.mkIf config.extras.devel.enable {
        environment.systemPackages = with pkgs; [
          patchelf
          imhex

          man-pages
          man-pages-posix

          rustup
          gcc
          gdb
          gnumake

          clang
          clang-tools
          clang-manpages
        ];

        documentation = {
          dev.enable = true;
          doc.enable = false;
          man.cache.enable = true;
        };
      };
    };
}
