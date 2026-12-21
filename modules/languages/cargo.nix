{ config, ... }:
let
  buildRoot = "/persistent/cargo-build";
in
{
  flake.modules.nixos.foundation.systemd.tmpfiles.rules = [
    "v ${buildRoot} 0755 ${config.flake.meta.owner.username} users 30d"
  ];

  flake.modules.homeManager.linux.programs = {
    cargo = {
      enable = true;
      package = null;
      settings.build.build-dir = "${buildRoot}/{workspace-path-hash}";
    };
    nhx.languages.language-server.rust-analyzer.config.cargo.extraEnv.CARGO_BUILD_BUILD_DIR =
      "${buildRoot}/rust-analyzer/{workspace-path-hash}";
  };
}
