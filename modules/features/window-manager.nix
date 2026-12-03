{
  flake.modules.darwin.window-manager = {
    homebrew.casks = [ "rectangle" ];
  };

  flake.modules.nixos.window-manager = { pkgs, ... }: {
    programs.sway = {
      enable = true;
      wrapperFeatures.gtk = true;
      extraOptions = [ "--unsupported-gpu" ];
      extraSessionCommands = ''
        export WLR_NO_HARDWARE_CURSORS=1
      '';
      extraPackages = [ ];
    };

    xdg.portal.wlr.settings.screencast = {
      chooser_type = "simple";
      chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
    };

    services.displayManager.ly.enable = true;

    security.polkit.enable = true;
    security.pam.services.swaylock = { };
  };

  flake.modules.homeManager.window-manager = { config, lib, pkgs, ... }:
    let
      mod = "Mod4";
      accent = "$" + config.catppuccin.accent;

      screenshot = args: ''
        exec sh -c 'mkdir -p ~/Pictures/Screenshots && grim ${args} - | tee ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png | wl-copy'
      '';
      wpctl = "exec ${pkgs.wireplumber}/bin/wpctl";

      i3statusWithClicks = pkgs.writeShellScript "i3status-with-clicks" ''
        trap 'kill 0' EXIT
        ${config.programs.i3status.package}/bin/i3status | {
          read -r _header
          echo '{"version":1,"click_events":true}'
          exec cat
        } &
        while read -r event; do
          case "$event" in
            *'"volume"'*) setsid -f ghostty --class=floating.pulsemixer -e pulsemixer >/dev/null 2>&1 ;;
          esac
        done
      '';

      azertyNumbers = [
        "ampersand" "eacute" "quotedbl" "apostrophe" "parenleft"
        "minus" "egrave" "underscore" "ccedilla" "agrave"
      ];
      workspaceBinds = lib.mergeAttrsList (lib.imap1 (i: key: {
        "${mod}+${key}" = "workspace number ${toString i}";
        "${mod}+Shift+${key}" = "move container to workspace number ${toString i}";
      }) azertyNumbers);
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      wayland.windowManager.sway = {
        enable = true;
        package = null;

        config = {
          modifier = mod;
          terminal = "ghostty";
          menu = "fuzzel";
          fonts = {
            names = [ "FantasqueSansM Nerd Font" ];
            size = 11.0;
          };
          defaultWorkspace = "workspace number 1";

          input."type:keyboard" = {
            xkb_layout = "fr";
            xkb_variant = "azerty";
            xkb_numlock = "enabled";
          };

          output."*".bg = "${../../assets/wallpapers/the-harvest-robert-zund.jpg} fill";
          output."ASUSTek COMPUTER INC XG27AQWMG TCLMTF070804" = {
            mode = "2560x1440@279.961Hz";
            position = "0 0";
          };

          window = {
            border = 2;
            titlebar = true;
            commands = [
              { criteria.app_id = "^floating\\."; command = "floating enable"; }
              { criteria.title = "^[Pp]icture[- ]in[- ][Pp]icture$"; command = "floating enable"; }
            ];
          };
          floating = {
            border = 2;
            titlebar = true;
          };

          colors = {
            background = "$base";
            focused = {
              border = accent;
              background = accent;
              text = "$crust";
              indicator = "$teal";
              childBorder = accent;
            };
            focusedInactive = {
              border = "$surface1";
              background = "$surface1";
              text = "$text";
              indicator = "$surface1";
              childBorder = "$surface1";
            };
            unfocused = {
              border = "$mantle";
              background = "$mantle";
              text = "$subtext0";
              indicator = "$mantle";
              childBorder = "$mantle";
            };
            urgent = {
              border = "$red";
              background = "$red";
              text = "$crust";
              indicator = "$red";
              childBorder = "$red";
            };
            placeholder = {
              border = "$base";
              background = "$base";
              text = "$text";
              indicator = "$base";
              childBorder = "$base";
            };
          };

          bars = [
            {
              position = "bottom";
              statusCommand = "${i3statusWithClicks}";
              fonts = {
                names = [ "FantasqueSansM Nerd Font" ];
                size = 11.0;
              };
              colors = {
                background = "$crust";
                statusline = "$text";
                separator = "$surface2";
                focusedWorkspace = {
                  border = accent;
                  background = accent;
                  text = "$crust";
                };
                activeWorkspace = {
                  border = "$surface1";
                  background = "$surface1";
                  text = "$text";
                };
                inactiveWorkspace = {
                  border = "$mantle";
                  background = "$mantle";
                  text = "$subtext0";
                };
                urgentWorkspace = {
                  border = "$red";
                  background = "$red";
                  text = "$crust";
                };
                bindingMode = {
                  border = "$red";
                  background = "$red";
                  text = "$crust";
                };
              };
            }
          ];

          keybindings = lib.mkOptionDefault (workspaceBinds // {
            "${mod}+twosuperior" = "scratchpad show";
            "${mod}+Shift+twosuperior" = "move scratchpad";

            "${mod}+space" = "exec fuzzel";
            "${mod}+q" = "kill";

            "${mod}+c" = "exec sh -c 'cliphist list | fuzzel --dmenu | cliphist decode | wl-copy'";
            "${mod}+Alt+l" = "exec swaylock -f";

            "Print" = screenshot ''-g "$(slurp)"'';
            "Shift+Print" = screenshot "";

            "XF86AudioRaiseVolume" = "${wpctl} set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+";
            "XF86AudioLowerVolume" = "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-";
            "XF86AudioMute" = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
            "XF86AudioMicMute" = "${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          });
        };
      };

      wayland.systemd.target = "sway-session.target";

      home.packages = with pkgs; [ swaybg grim slurp ];
    };
}
