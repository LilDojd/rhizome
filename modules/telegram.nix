{ config, lib, ... }:
{
  nixpkgs.overlays = [
    (
      _: prev:
      prev.lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
        # TODO: drop once nixpkgs builds microsoft-gsl with Clang 23 on Darwin.
        microsoft-gsl = prev.microsoft-gsl.overrideAttrs (old: {
          env = old.env // {
            NIX_CFLAGS_COMPILE = toString [
              old.env.NIX_CFLAGS_COMPILE
              "-Wno-error=lifetime-safety-intra-tu-suggestions"
              "-Wno-error=lifetime-safety-intra-tu-constructor-suggestions"
            ];
          };
        });
      }
    )
  ];

  flake.modules.nixos.foundation.environment.persistence."/persistent".users.${config.flake.meta.owner.username}.directories =
    [
      ".local/share/TelegramDesktop"
    ];
  flake.modules.homeManager.gui =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.telegram-desktop ];
    };

  flake.modules.homeManager.hyprland.wayland.windowManager.hyprland.settings.window_rule =
    lib.mkBefore
      [
        {
          match.class = "^(org\\.telegram\\.desktop)$";
          tag = "+im";
        }
      ];
}
