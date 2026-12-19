{
  inputs,
  ...
}:
{
  flake.nixosModules.nushell =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      imports = [
        inputs.wrappers.nixosModules.nushell
      ];

      environment.shells = [ config.wrappers.nushell.wrapper ];

      programs.nushell = {
        enable = true;
        package = config.wrappers.nushell.wrapper;
      };

      wrappers.nushell = {
        "config.nu".content = ''
          alias ll = eza --long
          alias lt = eza --tree
          alias icat = kitten icat
          alias v = nvim

          $env.EDITOR = "nvim"

          $env.config.show_banner = false
          $env.config.table.mode = "rounded"
          $env.config.highlight_resolved_externals = true

          source "${config.wrappers.nushell.constructFiles.zoxide.path}"
          alias cd = z

          def --env y [...args] {
            let tmp = (mktemp -t "yazi-cwd.XXXXXX")
            yazi ...$args --cwd-file $tmp
            let cwd = if ($tmp | path exists) { open --raw $tmp | str trim } else { "" }
            if ($cwd | is-not-empty) and ($cwd != $env.PWD) and ($cwd | path exists) {
              cd $cwd
            }
            rm -f $tmp
          }

          source "${config.wrappers.nushell.constructFiles.starship.path}"
        '';

        constructFiles = {
          fzf = {
            relPath = "share/nushell/vendor/autoload/zz-fzf.nu";
            builder = ''
              ${lib.getExe pkgs.fzf} --nushell > "$2"
            '';
          };
          starship = {
            relPath = "starship.nu";
            builder = ''
              ${lib.getExe pkgs.starship} init nu > "$2"
            '';
          };
          zoxide = {
            relPath = "zoxide.nu";
            builder = ''
              ${lib.getExe pkgs.zoxide} init nushell > "$2"
            '';
          };
        };
      };
    };
}
