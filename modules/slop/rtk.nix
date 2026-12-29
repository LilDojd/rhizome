{
  flake.modules.homeManager.slop =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.rtk ];
      programs.pi.coding-agent.extensions = [ "${pkgs.rtk.src}/hooks/pi/rtk.ts" ];
    };
}
