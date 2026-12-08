{
  flake.nixosModules.searx =
    { config, pkgs, ... }:
    {
      sops.secrets.searx_secret = { };

      sops.templates."searx.env" = {
        content = "SEARXNG_SECRET=${config.sops.placeholder.searx_secret}\n";
        restartUnits = [
          "searx-init.service"
          "searx.service"
        ];
      };

      services.searx = {
        enable = true;
        environmentFile = config.sops.templates."searx.env".path;

        settings = {
          server = {
            bind_address = "127.0.0.1";
            port = 8888;
            secret_key = "$SEARXNG_SECRET";
            limiter = false;
          };

          search.formats = [
            "html"
            "json"
          ];
        };
      };

      environment.systemPackages = with pkgs; [
        python3Packages.trafilatura
      ];
    };
}
