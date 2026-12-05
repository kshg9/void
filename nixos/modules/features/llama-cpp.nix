{
  flake.nixosModules.llamaCpp =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.llama-cpp-cuda
      ];
    };
}
