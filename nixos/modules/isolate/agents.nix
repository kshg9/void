{
  inputs,
  self,
  ...
}:
{
  flake.hjemModules.isolate-agents =
    {
      pkgs,
      ...
    }:
    let
      llmPkgs = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
      jail = inputs.jail-nix.lib.init pkgs;

      helpers = self.lib.jailHelpers pkgs;
      mkJailedDesktop = self.lib.mkJailedDesktop pkgs pkgs.lib;
      agent-runtime = helpers.agentRuntime jail;

      zcodePkg = llmPkgs.zcode;

      zcodeJailed = jail "zcode" zcodePkg (
        with jail.combinators;
        [
          agent-runtime
          (persist-home "zcode")
          network
          gui
          gpu
          unsafe-dbus
          open-urls-in-browser

          (try-readwrite "/tmp")

          (try-readwrite (noescape "~/Projects"))
          (try-readwrite (noescape "~/Documents"))
          (try-readwrite (noescape "~/Downloads"))
        ]
      );
    in
    {
      packages = [
        (mkJailedDesktop zcodeJailed zcodePkg)
      ];
    };
}
