{
  flake.modules.nixos.sound = {
    security.rtkit.enable = true;
    programs.dconf.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };

  flake.modules.homeManager.sound = {
    services.easyeffects.enable = true;
  };
}
