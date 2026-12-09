{
  inputs,
  self,
  ...
}:
{
  flake.hjemModules.isolate-apps =
    {
      pkgs,
      ...
    }:
    let
      jail = inputs.jail-nix.lib.init pkgs;

      mkJailedDesktop = self.lib.mkJailedDesktop pkgs pkgs.lib;

      vesktopPkg = pkgs.vesktop;
      bravePkg = pkgs.brave-origin;

      braveJailed = jail "brave" bravePkg (
        with jail.combinators;
        [
          (persist-home "brave")
          (write-text "/etc/brave/policies/managed/searx.json" (
            builtins.toJSON {
              DefaultSearchProviderEnabled = true;
              DefaultSearchProviderKeyword = "searx";
              DefaultSearchProviderName = "SearXNG";
              DefaultSearchProviderImageURL = "http://127.0.0.1:8888/favicon.ico";
              DefaultSearchProviderSearchURL = "http://127.0.0.1:8888/search?q={searchTerms}";
            }
          ))
          network
          gui
          (add-pkg-deps [ pkgs.wl-clipboard ])
          gpu
          pipewire
          pulse
          unsafe-dbus
          camera

          (try-readwrite (noescape "~/Downloads"))
          (try-readwrite (noescape "~/Documents"))
          (try-readwrite (noescape "~/Pictures"))
          (try-readwrite "/tmp")
        ]
      );

      vesktopJailed = jail "vesktop" vesktopPkg (
        with jail.combinators;
        [
          (persist-home "vesktop")
          network
          gui
          (add-pkg-deps [ pkgs.wl-clipboard ])
          gpu
          pipewire
          pulse
          unsafe-dbus
          camera

          (try-readwrite (noescape "~/Downloads"))
          (try-readwrite (noescape "~/Documents"))
          (try-readwrite (noescape "~/Pictures"))
        ]
      );
    in
    {
      packages = [
        (mkJailedDesktop braveJailed bravePkg)
        (mkJailedDesktop vesktopJailed vesktopPkg)
      ];
    };
}
