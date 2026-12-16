{
  flake.modules.nixos.gaming = { pkgs, ... }: {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    programs.gamemode.enable = true;

    environment.systemPackages = [ pkgs.prismlauncher ];

    hardware.graphics.enable32Bit = true;
  };

  flake.modules.homeManager.gaming = { pkgs, ... }:
    let
      pname = "curseforge";
      version = "1.300.0";
      build = "31983";

      src = pkgs.fetchurl {
        url = "https://curseforge.overwolf.com/electron/linux/CurseForge-${version}-${build}.AppImage";
        hash = "sha256-LZlOEGSNdVZMaLJx6pfwLaDeW4kHsDRszMiOYQjRvQk=";
      };

      extracted = pkgs.appimageTools.extract { inherit pname version src; };

      curseforge = pkgs.appimageTools.wrapType2 { inherit pname version src; };
    in
    {
      home.packages = [ curseforge ];

      xdg.desktopEntries.curseforge = {
        name = "CurseForge";
        genericName = "CurseForge";
        comment = "The Easiest Way to Manage Your Mods";
        exec = "curseforge %U";
        icon = "${extracted}/usr/share/icons/hicolor/512x512/apps/curseforge.png";
        categories = [ "Utility" ];
        mimeType = [
          "x-scheme-handler/curseforge"
          "x-scheme-handler/cfauth"
          "x-scheme-handler/curseforge-checkout"
        ];
        settings.StartupWMClass = "CurseForge";
      };
    };
}
