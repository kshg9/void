{ ... }: {
  flake.nixosModules.cachix = { ... }: {
    nix.settings = {
      extra-substituters = [
        "https://cache.nixos-cuda.org"
        "https://nix-community.cachix.org"
        "https://noctalia.cachix.org"
        "https://cache.numtide.com"
        "https://kshg9.cachix.org"
        "https://cache.manic.systems"
        "https://cache.flox.dev"
      ];
      extra-trusted-public-keys = [
        "kshg9.cachix.org-1:L0w+khDGq6np2BB6jCPtPF9esrqbT6nmkDD9nt7RiwM="
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
        "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
      ];
    };
  };
}
