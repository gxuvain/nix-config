{
  flake.modules.darwin.window-manager = {
    homebrew.casks = [ "rectangle" ];
  };

  flake.modules.nixos.window-manager = { pkgs, ... }: {
    programs.niri.enable = true;

    environment.systemPackages = [
      pkgs.xwayland-satellite
      pkgs.playerctl
    ];
  };

  flake.modules.homeManager.window-manager = { lib, pkgs, ... }:
    let
      niriDefaults = pkgs.runCommand "niri-default-config.kdl" { } ''
        cp ${pkgs.niri.src}/resources/default-config.kdl $out
        substituteInPlace $out --replace-fail 'spawn-at-startup "waybar"' ""
      '';

      workspaceBinds = lib.concatImapStrings (i: key:
        "    Mod+${key} { focus-workspace ${toString i}; }\n"
        + "    Mod+Ctrl+${key} { move-column-to-workspace ${toString i}; }\n"
      ) [ "ampersand" "eacute" "quotedbl" "apostrophe" "parenleft" "minus" "egrave" "underscore" "ccedilla" ];
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      xdg.configFile."niri/config.kdl".text = lib.mkBefore ''
        include "${niriDefaults}"

        output "ASUSTek COMPUTER INC XG27AQWMG TCLMTF070804" {
            mode "2560x1440@279.961"
        }

        hotkey-overlay {
            skip-at-startup
        }

        window-rule {
            match title="^[Pp]icture[- ]in[- ][Pp]icture$"
            open-floating true
        }

        binds {
            Mod+Return hotkey-overlay-title="Open a Terminal: ghostty" { spawn "ghostty"; }
            Mod+B hotkey-overlay-title="Open the Browser: Helium" { spawn "helium"; }
            Mod+E hotkey-overlay-title="Open the File Explorer: Luciole" { spawn "luciole"; }
            Mod+S hotkey-overlay-title="Open Music: Spotify" { spawn "spotify"; }
            Mod+Shift+D hotkey-overlay-title="Open Communication: Vesktop" { spawn "vesktop"; }
            Mod+P hotkey-overlay-title="Open Passwords: 1Password" { spawn "1password"; }
            Mod+Shift+S hotkey-overlay-title="Take a Screenshot" { screenshot; }
            Mod+parenright { set-column-width "-10%"; }
        ${workspaceBinds}}
      '';
    };
}
