{
  flake.nixosModules.nvidia =
    {
      config,
      lib,
      ...
    }:
    lib.mkIf config.extras.nvidia.enable {
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        open = true;
        modesetting.enable = true;

        prime = {
          offload = {
            enable = true;
            enableOffloadCmd = true;
          };
          nvidiaBusId = lib.mkForce "PCI:1:0:0";
          amdgpuBusId = lib.mkForce "PCI:5:0:0";
        };

        powerManagement = {
          enable = true;
          finegrained = true;
        };

        nvidiaSettings = true;
        package = config.boot.kernelPackages.nvidiaPackages.stable;
      };

      hardware.graphics = {
        enable = true;
        enable32Bit = true;
      };
    };
}
