{
  flake.modules.darwin."darwinConfigurations/darwinforest" =
    {
      darwinModules,
      ...
    }:
    {
      nixpkgs.hostPlatform = "aarch64-darwin";
      imports = with darwinModules; [
        foundation
        yawner
        agenix
        slop
      ];
    };
}
