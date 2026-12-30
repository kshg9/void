{ inputs, ... }:
{
  flake.nixosModules.inference =
    { pkgs, ... }:
    let
      cache = inputs.uriel-cache.packages.${pkgs.stdenv.hostPlatform.system};

      pkgsCuda = import inputs.nixpkgs {
        system = pkgs.stdenv.hostPlatform.system;
        config = {
          allowUnfree = true;
          cudaSupport = true;
        };
      };

      comfyui = inputs.wrappers.lib.wrapPackage {
        inherit pkgs;
        package = pkgsCuda.comfyui.override {
          extraPackages = ps: [ ps.gguf ];
        };
        flags = {
          # true means "pass the flag with no value"
          "--lowvram" = true;
          "--cpu-vae" = true;
          "--reserve-vram" = "1";
          "--base-directory" = "/home/kdj/comfyui";
        };
      };
    in
    {
      environment.systemPackages = [
        pkgs.huggingface-cli
        cache.llama-cpp
        # cache.stable-diffusion-cpp
        # comfyui
      ];
    };
}
