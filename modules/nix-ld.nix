{ inputs, ... }:
{
  flake-file.inputs.nix-alien = {
    url = "github:thiagokokada/nix-alien";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      nix-index-database.follows = "nix-index-database";
      flake-compat.follows = "dedupe_flake-compat";
    };
  };

  nixpkgs.overlays = [
    inputs.nix-alien.overlays.default
  ];

  flake.modules.nixos.foundation =
    { pkgs, ... }:
    let
      python3 = pkgs.python3.override {
        packageOverrides = final: previous: {
          # TODO: drop when vaa and deal build with flit-core 4
          vaa = previous.vaa.override { flit-core = final.flit-core_3; };
          deal = previous.deal.override { flit-core = final.flit-core_3; };
        };
      };
    in
    {
      environment.systemPackages = [
        (pkgs.nix-alien.override { inherit python3; })
      ];
      programs.nix-ld.enable = true;
      programs.nix-ld.libraries =
        with pkgs;
        [
          fuse
          libbsd
          curl
        ]
        ++ (appimageTools.defaultFhsEnvArgs.targetPkgs pkgs)
        ++ (appimageTools.defaultFhsEnvArgs.multiPkgs pkgs);
    };
}
