{ config, ... }:
{
  flake.modules.nixos.foundation = {
    environment.persistence."/persistent".directories = [
      {
        directory = "/var/lib/docker";
        mode = "0710";
      }
    ];
    users.users.${config.flake.meta.owner.username}.extraGroups = [ "docker" ];
    virtualisation.docker = {
      enable = true;
      storageDriver = "btrfs";
    };
  };
}
