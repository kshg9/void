{
  flake.nixosModules.container =
    {
      lib,
      config,
      ...
    }:
    {
      config = lib.mkIf config.extras.container.enable {
        virtualisation = {
          podman.enable = true;
          incus = {
            enable = true;

            # Declarative equivalent of `incus admin init --minimal`.
            preseed = {
              networks = [
                {
                  config = {
                    "ipv4.address" = "10.0.100.1/24";
                    "ipv4.nat" = "true";
                  };
                  name = "incusbr0";
                  type = "bridge";
                }
              ];

              profiles = [
                {
                  devices = {
                    eth0 = {
                      name = "eth0";
                      network = "incusbr0";
                      type = "nic";
                    };
                    root = {
                      path = "/";
                      pool = "default";
                      type = "disk";
                    };
                  };
                  name = "default";
                }
              ];

              storage_pools = [
                {
                  config.source = "/var/lib/incus/storage-pools/default";
                  driver = "dir";
                  name = "default";
                }
              ];
            };
          };
        };

        system.serviceRegistry.incus.state.directories = [ "incus" ];

        networking = {
          nftables.enable = true;
          firewall.trustedInterfaces = [ "incusbr0" ];
        };
      };
    };
}
