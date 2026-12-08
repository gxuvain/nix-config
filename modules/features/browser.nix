{ inputs, ... }:
{
  flake.modules.darwin.browser = {
    homebrew.casks = [
      "helium-browser"
    ];
  };

  flake.modules.nixos.browser = {
    imports = [
      inputs.helium.nixosModules.default
    ];

    programs.helium.enable = true;
  };
}
