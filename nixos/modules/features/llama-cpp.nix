{
  flake.nixosModules.inference =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        pkgs.huggingface-cli
        pkgs.llama-cpp-cuda
        pkgs.stable-diffusion-cpp-cuda
      ];
    };
}
