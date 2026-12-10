{ inputs, ... }:
{
  flake.modules.darwin.music = {
    homebrew.casks = [ "spotify" ];
  };

  flake.modules.nixos.music = {
    imports = [ inputs.spicetify-nix.nixosModules.spicetify ];

    programs.spicetify.enable = true;

    networking.firewall.allowedTCPPorts = [ 57621 ];
    networking.firewall.allowedUDPPorts = [ 5353 ];
  };
}
