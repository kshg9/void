{
  self,
  ...
}:
{
  flake.nixosModules.userYjh =
    let
      user = "yjh";
    in
    {
      imports = [
        (self.userBase user)
      ];

      users.users.${user} = {
        extraGroups = [
          "networkmanager"
          "lp"
        ];
        hashedPasswordFile = "/persist/passwords/${user}";
      };

      systemd.tmpfiles.rules = [
        "d /home/${user} 0700 ${user} users 3d"
        "x /home/${user}/.config"
      ];

      hjem.users.${user} = {
        imports = [
          self.hjemModules.gtk
        ];
      };
    };
}
