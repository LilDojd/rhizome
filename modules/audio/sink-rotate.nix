{ lib, ... }:
{
  flake.modules.homeManager.linux =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.sink-rotate ];
      wayland.windowManager.hyprland.settings.bind = [
        {
          _args = [
            (lib.generators.mkLuaInline ''modifier .. " + C"'')
            (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${builtins.toJSON (lib.getExe pkgs.sink-rotate)})")
          ];
        }
      ];
    };
}
