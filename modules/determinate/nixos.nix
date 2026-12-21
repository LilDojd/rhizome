{ inputs, config, ... }:
{
  flake.modules.nixos.foundation = { pkgs, ... }: {
    imports = [ inputs.determinate.nixosModules.default ];
    environment.systemPackages = [ pkgs.fh ];
    environment.persistence."/persistent".users.${config.flake.meta.owner.username}.directories = [
      ".local/state/nix/profiles/channels"
    ];
  };
}
