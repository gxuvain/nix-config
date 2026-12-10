{ inputs, ... }:
let
  font = "FantasqueSansM Nerd Font";
in
{
  flake.modules.darwin.theme = {
    homebrew.casks = [ "font-fantasque-sans-mono-nerd-font" ];
  };

  flake.modules.nixos.theme = { pkgs, ... }: {
    imports = [ inputs.stylix.nixosModules.stylix ];

    stylix = {
      enable = true;
      polarity = "dark";
      base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

      fonts = {
        monospace = {
          package = pkgs.nerd-fonts.fantasque-sans-mono;
          name = font;
        };
        sansSerif = {
          package = pkgs.nerd-fonts.fantasque-sans-mono;
          name = font;
        };
        serif = {
          package = pkgs.nerd-fonts.fantasque-sans-mono;
          name = font;
        };
        emoji = {
          package = pkgs.noto-fonts-color-emoji;
          name = "Noto Color Emoji";
        };
        sizes.terminal = 17;
      };

      cursor = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
        size = 24;
      };

      icons = {
        enable = true;
        package = pkgs.adwaita-icon-theme;
        dark = "Adwaita";
        light = "Adwaita";
      };
    };

    programs.dconf.enable = true;

    fonts.packages = [ pkgs.noto-fonts ];
  };

  flake.modules.homeManager.theme = { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.noctalia.settings.theme.templates.builtin_ids = [ "niri" "luciole" ];

      xdg.configFile."niri/config.kdl".text = lib.mkOrder 2000 ''
        include optional=true "noctalia.kdl"
      '';
    };
}
