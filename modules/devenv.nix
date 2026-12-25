{ withSystem, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      # TODO: drop when devenv supports libgit2 2.0
      devenv = prev.devenv.override {
        nixVersions = final.nixVersions // {
          nixComponents_git = final.nixVersions.nixComponents_git.overrideScope (
            _: _: { inherit (final) libgit2; }
          );
        };
      };
    })
  ];

  perSystem =
    { pkgs, ... }:
    {
      packages = {
        devenv = pkgs.devenv;
      };
    };

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = withSystem pkgs.stdenv.hostPlatform.system (
        psArgs: with psArgs.config.packages; [ devenv ]
      );

      programs.fish.shellInit = ''
        ${pkgs.devenv}/bin/devenv hook fish | source
      '';
    };
}
