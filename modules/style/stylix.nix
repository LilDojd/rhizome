{ inputs, ... }:
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs = {
      flake-parts.follows = "flake-parts";
      nixpkgs.follows = "nixpkgs";
      nur.follows = "dedupe_nur";
      systems.follows = "systems";
      tinted-schemes.follows = "tinted-schemes";
    };
  };

  flake.modules = {
    nixos.foundation = {
      imports = [ inputs.stylix.nixosModules.stylix ];
      stylix = {
        enable = true;
        homeManagerIntegration.autoImport = false;
        targets.kmscon.enable = false;
        # TODO: Re-enable Stylix release checks once Stylix targets nixpkgs 27.05.
        enableReleaseChecks = false;
      };
    };

    darwin.foundation = {
      imports = [ inputs.stylix.darwinModules.stylix ];
      stylix = {
        enable = true;
        homeManagerIntegration.autoImport = false;
        enableReleaseChecks = false;
      };
    };

    homeManager.base = {
      imports = [ inputs.stylix.homeModules.stylix ];
      stylix.enable = true;
      stylix.overlays.enable = false;
      stylix.enableReleaseChecks = false;
      # TODO: Drop this once Stylix's river target sets wayland.windowManager.river-classic.
      stylix.targets.river.enable = false;
      # TODO: Re-enable the Home Manager release check once it targets nixpkgs 27.05.
      home.enableNixpkgsReleaseCheck = false;
    };

  };
}
