{ inputs, ... }:
let
  font = "FantasqueSansM Nerd Font";
in
{
  flake.modules.darwin.theme = {
    homebrew.casks = [
      "font-fantasque-sans-mono-nerd-font"
    ];
  };

  flake.modules.nixos.theme = { pkgs, ... }: {
    imports = [ inputs.catppuccin.nixosModules.catppuccin ];

    catppuccin = {
      enable = true;
      autoEnable = true;
      flavor = "mocha";
    };

    fonts.packages = with pkgs; [
      nerd-fonts.fantasque-sans-mono
      noto-fonts
      noto-fonts-color-emoji
    ];

    fonts.fontconfig.defaultFonts = {
      monospace = [ font ];
      sansSerif = [ font ];
      serif = [ font ];
      emoji = [ "Noto Color Emoji" ];
    };

    programs.dconf.enable = true;
  };

  flake.modules.homeManager.theme = { lib, pkgs, ... }: {
    imports = [ inputs.catppuccin.homeModules.catppuccin ];

    config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      catppuccin = {
        enable = true;
        autoEnable = true;
        flavor = "mocha";
        delta.enable = false;
      };

      home.pointerCursor = {
        enable = true;
        name = "Bibata-Modern-Classic";
        package = pkgs.bibata-cursors;
        size = 24;
        gtk.enable = true;
        sway.enable = true;
      };

      gtk = {
        enable = true;
        colorScheme = "dark";
        font = {
          name = font;
          size = 11;
        };
      };

      dconf.settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        font-name = "${font} 11";
        document-font-name = "${font} 11";
        monospace-font-name = "${font} 11";
      };
    };
  };
}
