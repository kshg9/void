{
  outputs =
    { self, ... }@args:
    let
      pins = (import ./.tack) {
        overrides = args.tackOverrides or { };
      };

      inherit (pins.nixpkgs) lib;
      inherit (lib.fileset) toList fileFilter;

      isNixModule = file: file.hasExt "nix" && file.name != "flake.nix" && !lib.hasPrefix "_" file.name;

      importTree = path: toList (fileFilter isNixModule path);

      mkFlake = pins.flake-parts.lib.mkFlake {
        inputs = pins // {
          inherit self;
        };
      };
    in
    mkFlake {
      imports =
        importTree ./nixos/hosts
        ++ importTree ./nixos/lib
        ++ importTree ./nixos/modules
        ++ importTree ./packages
        ++ [ pins.disko.flakeModules.default ];

      systems = [ "x86_64-linux" ];
      perSystem =
        { system, ... }:
        {
          _module.args.pkgs = pins.nixpkgs.legacyPackages.${system};
        };
    };
}
