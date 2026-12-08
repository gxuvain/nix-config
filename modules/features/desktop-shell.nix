{
  flake.modules.nixos.desktop-shell = {
    services.displayManager.noctalia-greeter.enable = true;
  };

  flake.modules.homeManager.desktop-shell = { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.noctalia = {
        enable = true;
        settings.shell.polkit_agent = true;
      };

      xdg.configFile."niri/config.kdl".text = lib.mkAfter ''
        include "desktop-shell.kdl"
      '';

      xdg.configFile."niri/desktop-shell.kdl".text = ''
        spawn-at-startup "noctalia"

        debug {
            honor-xdg-activation-with-invalid-serial
        }

        binds {
            Mod+Space hotkey-overlay-title="Run an Application: Noctalia" { spawn-sh "noctalia msg panel-toggle launcher"; }
            Super+Alt+L hotkey-overlay-title="Lock the Screen: Noctalia" { spawn-sh "noctalia msg session lock"; }
        }
      '';
    };
}
