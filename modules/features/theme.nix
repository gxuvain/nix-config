{ inputs, ... }:
let
  font = "FantasqueSansM Nerd Font";
  wallpaper = "the-harvest-robert-zund.jpg";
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

  flake.modules.homeManager.theme = { config, lib, pkgs, ... }: {
    imports = [ inputs.catppuccin.homeModules.catppuccin ];

    config = lib.mkMerge [
      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        xdg.dataFile."wallpapers" = {
          source = ../../assets/wallpapers;
          recursive = true;
        };

        home.activation.setWallpaper = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
          run /usr/bin/osascript -e 'tell application "System Events" to tell every desktop to set picture to "${config.xdg.dataHome}/wallpapers/${wallpaper}"' \
            || echo "warning: failed to set macOS wallpaper" >&2
        '';
      })

      (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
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
      })
    ];
  };
}
