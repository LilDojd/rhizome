{ lib, config, ... }:
{
  options.nix.settings = lib.mkOption { type = lib.types.lazyAttrsOf lib.types.anything; };
  config = {
    nix.settings = {
      download-buffer-size = 524288000;
      stalled-download-timeout = 30;
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
        "recursive-nix"
      ];
      extra-system-features = [ "recursive-nix" ];
      # export NIX_CONFIG="substituters = https://cache.nixos.org https://hyprland.cachix.org\ntrusted-public-keys = hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      extra-substituters = [
        "https://cache.nixos.org"
        "https://hyprland.cachix.org"
        "https://helix.cachix.org"
        "https://nix-community.cachix.org"
        "https://install.determinate.systems"
        "https://cache.numtide.com?priority=50"
      ];
      extra-trusted-public-keys = [
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "helix.cachix.org-1:ejp9KQpR1FBI2onstMQ34yogDm4OgU2ru6lIwPvuCVs="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];

    };
    flake.modules = {
      nixos.foundation.environment.persistence."/persistent".users.${config.flake.meta.owner.username}.directories =
        [
          ".config/nix"
          ".local/share/nix"
          ".cache/nix"
        ];
      nixos.foundation.nix = {
        settings = config.nix.settings // {
          min-free = 32 * 1024 * 1024 * 1024;
          max-free = 64 * 1024 * 1024 * 1024;
        };
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };
        optimise.automatic = true;
      };
      nixos.agenix.nix = { inherit (config.nix) settings; };
      homeManager.base.nix = { inherit (config.nix) settings; };
    };
  };
}
