{ inputs, config, ... }:
{
  flake.modules.darwin.foundation = { pkgs, ... }: {
    imports = [ inputs.determinate.darwinModules.default ];
    environment.systemPackages = [ pkgs.fh ];
    nix.enable = false;
    determinateNix.customSettings = config.nix.settings // {
      trusted-users = [ config.flake.meta.owner.username ];
    };
  };
}
