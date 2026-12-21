{ config, ... }:
{
  nixpkgs.config.allowUnfreePackages = [ "obsidian" ];
  flake.modules = {
    nixos.foundation =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          obsidian
        ];
        environment.persistence."/persistent".users.${config.flake.meta.owner.username}.directories = [
          ".config/obsidian"
        ];
      };
    homeManager.gui.stylix.targets.obsidian.vaultNames = [ "vault" ];
  };
}
