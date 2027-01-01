{
  nixpkgs.overlays = [
    (_: prev: {
      # TODO: drop once nixpkgs libmediainfo builds against libzen 0.4.42
      libmediainfo = prev.libmediainfo.overrideAttrs (old: {
        postPatch = old.postPatch + ''
          substituteInPlace ../../../Source/MediaInfo/{File__Analyze,Video/File_Ffv1}.cpp \
            --replace-fail "BS->BufferUnderRun" "BS->BufferUnderRun()"
        '';
      });
    })
  ];

  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        atool
        dust
        fd
        file
        ripgrep
        ripgrep-all
        unzip
        tokei
        ffmpeg
        imagemagick
        poppler-utils
        jq
        p7zip
        resvg
        exiftool
        mediainfo
      ];
      programs = {
        yazi = {
          enable = true;
          enableFishIntegration = true;
          plugins = {
            inherit (pkgs.yaziPlugins) full-border;
            inherit (pkgs.yaziPlugins) smart-enter;
            inherit (pkgs.yaziPlugins) mime-ext;
          };
          initLua = ''
            			require("full-border"):setup()
                  require("smart-enter"):setup {
                    open_multi = true,
                  }
            		'';
        };
        bat.enable = true;
      };
    };
}
