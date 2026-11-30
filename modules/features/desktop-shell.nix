{
  flake.modules.homeManager.desktop-shell = { config, lib, pkgs, ... }:
    let
      swaylock = lib.getExe config.programs.swaylock.package;
      tui = class: cmd: "ghostty --class=floating.${class} -e ${cmd}";
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {

      programs.waybar = {
        enable = true;
        systemd.enable = true;

        settings.main = {
          layer = "top";
          position = "bottom";
          height = 20;
          spacing = 0;

          modules-left = [ "sway/workspaces" "sway/mode" ];
          modules-right = [ "network" "disk" "cpu" "memory" "pulseaudio" "clock" "tray" ];

          "sway/workspaces".disable-scroll = true;

          network = {
            format-ethernet = "E: {ipaddr}";
            format-linked = "E: no IP";
            format-disconnected = "E: down";
            tooltip = false;
          };
          disk = {
            path = "/";
            format = "{free}";
            tooltip = false;
          };
          cpu = {
            format = "{load}";
            tooltip = false;
          };
          memory = {
            format = "{used:0.1f} GiB | {avail:0.1f} GiB";
            tooltip = false;
          };
          pulseaudio = {
            format = "♪: {volume}%";
            format-muted = "♪: muted";
            on-click = tui "pulsemixer" "pulsemixer";
            tooltip = false;
          };
          clock = {
            format = "{:%Y-%m-%d %H:%M:%S}";
            interval = 1;
            tooltip = false;
          };
          tray = {
            icon-size = 14;
            spacing = 4;
          };
        };

        style = ''
          * {
            font-family: "FantasqueSansM Nerd Font";
            font-size: 11pt;
            min-height: 0;
            border: none;
            border-radius: 0;
            box-shadow: none;
            text-shadow: none;
          }

          window#waybar {
            background: @crust;
            color: @text;
          }

          #workspaces button,
          #mode {
            padding: 0 5px;
            margin: 1px 2px 1px 0;
            border: 1px solid @mantle;
            background: @mantle;
            color: @subtext0;
          }

          #workspaces button:hover {
            background: @mantle;
          }

          #workspaces button.visible {
            border-color: @surface1;
            background: @surface1;
            color: @text;
          }

          #workspaces button.focused {
            border-color: @accent;
            background: @accent;
            color: @crust;
          }

          #workspaces button.urgent,
          #mode {
            border-color: @red;
            background: @red;
            color: @crust;
          }

          /* i3bar separators between status blocks */
          #network, #disk, #cpu, #memory, #pulseaudio, #clock {
            padding: 0 6px;
            margin: 3px 0;
            border-right: 1px solid @surface2;
          }

          #clock { border-right: none; }
          #tray { padding: 0 4px; }

          /* i3status good / degraded / bad */
          #network { color: @green; }
          #network.disconnected, #network.linked { color: @red; }
          #pulseaudio.muted { color: @yellow; }
        '';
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
