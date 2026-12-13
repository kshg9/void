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
          use_default_settings.engines.remove = [
            "brave"
            "brave.images"
            "brave.videos"
            "brave.news"
          ];

          engines = [
            {
              name = "google";
              disabled = false;
            }
            {
              name = "bing";
              disabled = false;
            }
            {
              name = "yandex";
              disabled = false;
            }
            {
              name = "qwant";
              disabled = false;
            }
            {
              name = "yahoo";
              disabled = false;
            }
          ];

          general = {
            instance_name = "uriel search";
            enable_metrics = false;
          };

          server = {
            bind_address = "127.0.0.1";
            port = 8888;
            secret_key = "$SEARXNG_SECRET";
            limiter = false;
            image_proxy = true;
          };

          search.formats = [
            "html"
            "json"
          ];

          outgoing = {
            request_timeout = 5.0;
            max_request_timeout = 10.0;
            pool_connections = 100;
            enable_http2 = true;
          };

          ui = {
            default_theme = "simple";
            theme_args.simple_style = "auto";
            hotkeys = "vim";
          };
        };
      };

      environment.systemPackages = with pkgs; [
        mcp-searxng
      ];
    };
}
