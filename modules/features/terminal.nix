{ inputs, ... }:
{
  flake.modules.darwin.terminal = {
    homebrew.casks = [ "ghostty" ];
  };

  flake.modules.homeManager.terminal = { config, lib, pkgs, ... }: {
    home.packages = [
      inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

    xdg.configFile."herdr/config.toml".source = config.lib.file.mkOutOfStoreSymlink (
      "${config.home.homeDirectory}/Dev/nix-config/assets/herdr/config.toml"
    );

    programs.ghostty = {
      enable = true;
      package = if pkgs.stdenv.hostPlatform.isLinux then pkgs.ghostty else null;
      settings = {
        font-family = lib.mkDefault "FantasqueSansM Nerd Font";
        font-size = lib.mkDefault 17;
        theme = lib.mkDefault "Catppuccin Mocha";
        font-thicken = true;
      };
    };

    programs.zsh = {
      enable = true;
      history.path = "${config.home.homeDirectory}/.zsh_history";
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        c = "clear";
        ls = "eza --icons";
        ll = "eza -l --icons";
      };

      initContent = ''
        zstyle ':completion:*' menu select
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
        zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
      '';
    };

    programs.starship.enable = true;
  };
}
