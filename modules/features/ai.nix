{ inputs, ... }:
{
  flake.modules.darwin.ai = {
    homebrew.casks = [ "claude" ];
  };

  flake.modules.nixos.ai = { };

  flake.modules.homeManager.ai = { config, pkgs, ... }:
    let
      assets = "${config.home.homeDirectory}/Dev/nix-config/assets";
      inherit (config.lib.file) mkOutOfStoreSymlink;
    in
    {
      home.packages = with pkgs; [
        inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
        pi-coding-agent
        opencode
        t3code
      ];

      home.file.".pi/agent/settings.json".source =
        mkOutOfStoreSymlink "${assets}/pi/settings.json";
      home.file.".pi/agent/themes/catppuccin-mocha.json".source =
        mkOutOfStoreSymlink "${assets}/pi/themes/catppuccin-mocha.json";

      xdg.configFile."opencode/opencode.json".source =
        mkOutOfStoreSymlink "${assets}/opencode/opencode.json";
      xdg.configFile."opencode/cli.json".source =
        mkOutOfStoreSymlink "${assets}/opencode/cli.json";

      home.file.".agents/skills".source = mkOutOfStoreSymlink "${assets}/skills";
      xdg.stateFile."skills/.skill-lock.json".source =
        mkOutOfStoreSymlink "${assets}/skills-lock.json";
    };
}
