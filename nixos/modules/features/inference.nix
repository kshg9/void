{ inputs, ... }:
{
  flake.nixosModules.inference =
    { pkgs, ... }:
    let
      cache = inputs.uriel-cache.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      environment.systemPackages = [
        pkgs.huggingface-cli
        cache.llama-cpp
        cache.stable-diffusion-cpp
      ];
    };
}
