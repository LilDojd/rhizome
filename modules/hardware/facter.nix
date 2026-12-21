{
  flake.modules = {
    nixos.foundation.hardware.facter.detected.dhcp.enable = false;

    homeManager.linux =
      { pkgs, ... }:
      {
        home.packages = [ pkgs.nixos-facter ];
      };
  };
}
