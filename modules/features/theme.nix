let
  font = "FantasqueSansM Nerd Font";
in
{
  flake.modules.darwin.theme = {
    homebrew.casks = [ "font-fantasque-sans-mono-nerd-font" ];
  };

  flake.modules.nixos.theme = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.adwaita-icon-theme
      pkgs.adw-gtk3
    ];

    fonts.packages = with pkgs; [
      nerd-fonts.fantasque-sans-mono
      noto-fonts
      noto-fonts-color-emoji
    ];

    fonts.fontconfig.defaultFonts = {
      monospace = [ font ];
      sansSerif = [ font ];
      serif = [ font ];
    };
  };

  flake.modules.homeManager.theme = { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.noctalia.settings.theme = {
        builtin = "Catppuccin";
        templates.builtin_ids = [ "niri" "gtk3" "gtk4" "luciole" ];
      };

      xdg.configFile."niri/config.kdl".text = lib.mkOrder 2000 ''
        include optional=true "noctalia.kdl"
      '';

      home.pointerCursor = {
        enable = true;
        name = "Bibata-Modern-Classic";
        package = pkgs.bibata-cursors;
        size = 24;
      };
    };
}
