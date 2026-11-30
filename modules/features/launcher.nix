{
  flake.modules.darwin.launcher = {
    homebrew.casks = [ "tinycast" ];
  };

  flake.modules.homeManager.launcher = { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.fuzzel = {
        enable = true;
        settings = {
          main = {
            font = "FantasqueSansM Nerd Font:size=13";
            terminal = "ghostty";
            icons-enabled = false;
            lines = 10;
            width = 50;
          };
          border = {
            width = 2;
            radius = 0;
          };
        };
      };

      xdg.desktopEntries =
        let
          system = name: exec: {
            inherit name exec;
            genericName = "System";
            terminal = false;
            categories = [ "System" ];
          };
        in
        {
          system-lock = system "Lock" "swaylock -f";
          system-logout = system "Logout" "swaymsg exit";
          system-reload = system "Reload Sway" "swaymsg reload";
          system-suspend = system "Suspend" "systemctl suspend";
          system-reboot = system "Reboot" "systemctl reboot";
          system-shutdown = system "Shutdown" "systemctl poweroff";
        };
    };
}
