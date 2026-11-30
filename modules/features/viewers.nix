{
  flake.modules.homeManager.viewers = { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.zathura.enable = true;
      programs.imv.enable = true;
      programs.mpv.enable = true;

      xdg.mimeApps = {
        enable = true;
        defaultApplications =
          let
            assoc = app: types: lib.genAttrs types (_: [ app ]);
          in
          assoc "org.pwmt.zathura.desktop" [ "application/pdf" "application/epub+zip" ]
          // assoc "imv.desktop" [ "image/png" "image/jpeg" "image/gif" "image/webp" "image/bmp" "image/tiff" ]
          // assoc "mpv.desktop" [ "video/mp4" "video/x-matroska" "video/webm" "video/quicktime" "audio/mpeg" "audio/flac" "audio/ogg" ];
      };
    };
}
