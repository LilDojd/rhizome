{
  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  partitions.dev.module = { inputs, ... }: {
    imports = [ inputs.treefmt-nix.flakeModule ];
    perSystem = {
      treefmt = {
        projectRootFile = "flake.nix";
        programs = {
          clang-format.enable = true;
          nixfmt.enable = true;
          prettier.enable = true;
          rustfmt.enable = true;
          shfmt.enable = true;
          yamlfmt.enable = true;
        };
        settings = {
          on-unmatched = "fatal";
          global.excludes = [
            "*.jpg"
            "*.png"
            "*.toml"
            "*/.gitignore"
            "LICENSE"
            "README*"
            "*.age"
          ];
        };
      };
      pre-commit.settings.hooks.treefmt.enable = true;
    };
  };
}
