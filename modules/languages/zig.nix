{
  nixpkgs.overlays = [
    (final: prev: {
      # TODO: drop once nixpkgs zig_0_16 builds with the default Darwin LLVM
      zig_0_16 =
        if prev.stdenv.hostPlatform.isDarwin then
          prev.zig_0_16.override { inherit (final.llvmPackages_21) stdenv; }
        else
          prev.zig_0_16;
    })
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
