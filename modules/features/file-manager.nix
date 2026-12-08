{ inputs, ... }:
{
  flake.modules.nixos.file-manager = { lib, pkgs, ... }: {
    xdg.portal = {
      extraPortals = [ inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default ];
      config.niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "luciole" "gtk" ];
    };
    programs.niri.useNautilus = false;

    services.gvfs.enable = true;
  };
}
