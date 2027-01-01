{
  flake.lib.jailHelpers =
    pkgs:
    let
      agentRuntime =
        jail:
        jail.combinators.compose (
          with jail.combinators;
          [
            (fwd-env "PATH")
            (add-pkg-deps [
              pkgs.bash
              pkgs.coreutils
              pkgs.wl-clipboard
            ])
            (try-readonly "/nix")
            (try-readonly "/run/current-system")
            (try-readonly "/etc/profiles/per-user")
            (try-readonly "/etc/static")
            (try-readonly "/lib64")
            (try-readonly "/usr")
            (try-fwd-env "NIX_LD")
            (try-fwd-env "NIX_LD_LIBRARY_PATH")
          ]
        );
    in
    {
      inherit agentRuntime;
    };
}
