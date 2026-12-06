{ inputs, ... }:
{
  flake.nixosModules.inference =
    { pkgs, lib, ... }:
    let
      comp-pkg = import inputs.nixpkgs-infer {
        system = pkgs.stdenv.hostPlatform.system;
        config = {
          allowUnfree = true;
          cudaSupport = true;
        };
      };

      dropPrefixes = [
        "-DCMAKE_CUDA_ARCHITECTURES"
        "-DGGML_CUDA_FORCE_MMQ"
        "-DGGML_CUDA_FA_ALL_QUANTS"
        "-DGGML_CPU_ALL_VARIANTS"
        "-DLLAMA_BUILD_TESTS"
      ];

      optimizeFor1650 =
        pkg:
        pkg.overrideAttrs (old: {
          doCheck = false;
          cmakeFlags =
            (builtins.filter (f: !(lib.any (p: lib.hasPrefix p f) dropPrefixes)) (old.cmakeFlags or [ ]))
            ++ [
              "-DCMAKE_CUDA_ARCHITECTURES=75"
              "-DGGML_CUDA_FORCE_MMQ=ON"
              "-DGGML_CUDA_FA_ALL_QUANTS=OFF"
              "-DGGML_CPU_ALL_VARIANTS=OFF"
              "-DGGML_AVX2=ON"
              "-DGGML_FMA=ON"
              "-DGGML_F16C=ON"
              "-DGGML_BMI2=ON"
              "-DLLAMA_BUILD_TESTS=OFF"
            ];
        });
    in
    {
      environment.systemPackages = [
        pkgs.huggingface-cli
        (optimizeFor1650 comp-pkg.llama-cpp)
        (optimizeFor1650 comp-pkg.stable-diffusion-cpp-cuda)
      ];
    };
}
