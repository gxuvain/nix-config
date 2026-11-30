{
  flake.modules.homeManager.desktop-shell = { config, lib, pkgs, ... }:
    let
      swaylock = lib.getExe config.programs.swaylock.package;
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.i3status = {
        enable = true;
        general = {
          output_format = "i3bar";
          color_good = "#a6e3a1";
          color_degraded = "#f9e2af";
          color_bad = "#f38ba8";
        };
        modules."volume master" = {
          position = 7.5;
          settings = {
            format = "♪: %volume";
            format_muted = "♪: muted (%volume)";
            device = "pulse";
          };
        };
      };

      services.mako = {
        enable = true;
        settings = {
          font = "FantasqueSansM Nerd Font 11";
          border-size = 2;
          border-radius = 0;
          default-timeout = 5000;
        };
      };

      programs.swaylock = {
        enable = true;
        package = pkgs.swaylock-effects;
        settings = {
          screenshots = true;
          effect-blur = "7x5";
          clock = true;
          indicator = true;
          show-failed-attempts = true;
        };
      };

      services.swayidle = {
        enable = true;
        timeouts = [
          { timeout = 600; command = "${swaylock} -f"; }
          {
            timeout = 900;
            command = "${pkgs.sway}/bin/swaymsg 'output * power off'";
            resumeCommand = "${pkgs.sway}/bin/swaymsg 'output * power on'";
          }
        ];
        events.before-sleep = "${swaylock} -f";
      };

      services.cliphist.enable = true;

      services.polkit-gnome.enable = true;
      systemd.user.services.polkit-gnome = {
        Unit.After = lib.mkForce [ config.wayland.systemd.target ];
        Unit.PartOf = lib.mkForce [ config.wayland.systemd.target ];
        Install.WantedBy = lib.mkForce [ config.wayland.systemd.target ];
      };
    };
}
