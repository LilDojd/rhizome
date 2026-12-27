{
  nixpkgs.overlays = [
    (
      _: prev:
      prev.lib.optionalAttrs (prev.stdenv.hostPlatform.system == "aarch64-darwin") {
        # TODO: drop when nixpkgs caches Zig 0.16 for Darwin; bootstrapping needs 8 GB on a 7 GiB runner.
        zig_0_16 = prev.stdenvNoCC.mkDerivation (attrs: {
          pname = "zig";
          version = "0.16.0";
          inherit (prev.zig_0_16)
            setupHook
            env
            propagatedNativeBuildInputs
            meta
            ;
          src = prev.fetchurl {
            url = "https://ziglang.org/download/${attrs.version}/zig-aarch64-macos-${attrs.version}.tar.xz";
            hash = "sha256-sj1w3qqHm1wtSG7TMW9+qlPoSs9vycx0feFSRQ1AFIk=";
          };
          dontStrip = true;
          installPhase = ''
            runHook preInstall
            mkdir -p "$out/bin" "$out/lib"
            mv zig "$out/bin/"
            mv lib "$out/lib/zig"
            runHook postInstall
          '';
        });
      }
    )
  ];

  flake.modules = {
    homeManager.base =
      { ... }:
      {
        programs.nhx = {
          languages = {
            language = [
              {
                name = "zig";
                language-servers = [ "zls" ];
                auto-format = true;
              }
            ];
            language-server.zls.config.zls = {
              enable_build_on_save = true;
              warn_style = true;
              inlay_hints_hide_redundant_param_names = true;
              inlay_hints_hide_redundant_param_names_last_token = true;
            };
          };
        };
      };
  };
}
