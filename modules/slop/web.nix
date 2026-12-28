{ inputs, ... }:
{
  flake.modules.homeManager.slop =
    { lib, pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      dendriticSlop.piPackages = [ inputs.dendritic-slop.packages.${system}.pi-web-access ];
      programs.mcp.servers.agent-browser = {
        command = lib.getExe' inputs.llm-agents.packages.${system}.agent-browser "agent-browser";
        args = [ "mcp" ];
      };
    };
}
