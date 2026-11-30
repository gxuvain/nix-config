{ config, ... }:
let
  username = config.flake.username;
in
{
  flake.modules.darwin.security = {
    security.pam.services.sudo_local.touchIdAuth = true;
    homebrew.casks = [ "1password" "tailscale-app" ];
  };

  flake.modules.nixos.security = {
    programs._1password.enable = true;
    programs._1password-gui = {
      enable = true;
      polkitPolicyOwners = [ username ];
    };
  };

  flake.modules.homeManager.security = { config, lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        matchBlocks."*".identityAgent = "~/.1password/agent.sock";
      };

      home.sessionVariables.SSH_AUTH_SOCK = "$HOME/.1password/agent.sock";

      systemd.user.services =
        let
          trayApp = description: command: {
            Unit = {
              Description = description;
              PartOf = [ config.wayland.systemd.target ];
              After = [ config.wayland.systemd.target "waybar.service" ];
            };
            Service = {
              ExecStart = command;
              Restart = "on-failure";
              RestartSec = 2;
            };
            Install.WantedBy = [ config.wayland.systemd.target ];
          };
        in
        {
          _1password = trayApp "1Password" "/run/current-system/sw/bin/1password --silent";
        };
    };
}
