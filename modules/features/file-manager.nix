{
  flake.modules.nixos.file-manager = { pkgs, ... }: {
    programs.thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-archive-plugin
        thunar-volman
      ];
    };
    programs.xfconf.enable = true;

    services.gvfs.enable = true;
    services.tumbler.enable = true;
  };

  flake.modules.homeManager.file-manager = { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      wayland.windowManager.sway.config.keybindings = lib.mkOptionDefault { "Mod4+e" = "exec thunar"; };

      xdg.mimeApps.defaultApplications."inode/directory" = [ "thunar.desktop" ];
    };
}
