{
  config,
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = with modules; [
    niri
    xwayland-satellite
  ];

  options.niri.enable = lib.mkEnableOption "niri desktop";

  config = lib.mkIf config.niri.enable {
    # enable niri with xwayland-satellite
    programs = {
      niri.enable = true;
      xwayland-satellite.enable = true;
    };

    # install xdg-portal-gnome
    xdg.portal.portals = [ pkgs.xdg-desktop-portal-gnome ];

    # use gtk file picker when nautilus isn't installed
    environment.etc = lib.optionalAttrs (!lib.elem pkgs.nautilus config.environment.systemPackages) {
      "xdg/xdg-desktop-portal/niri-portals.conf".text = ''
        [preferred]
        default=gnome;gtk
        org.freedesktop.impl.portal.FileChooser=gtk
      '';
    };

    # fix swaylock authentication
    security.pam.services.swaylock.text = config.security.pam.services.login.text;
  };
}
