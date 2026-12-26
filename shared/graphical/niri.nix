{
  config,
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./pipewire.nix
    ./xdg.nix
  ]
  ++ (with modules; [
    niri
    xwayland-satellite
  ]);

  # enable niri with xwayland-satellite
  programs = {
    niri.enable = true;
    xwayland-satellite.enable = true;
  };

  # enable dbus
  services.dbus.enable = true;

  # enable seatd
  services.seatd.enable = true;
  users.users.vye.extraGroups = [ config.services.seatd.group "audio" "video" ];

  # install required xdg-portals
  xdg.portal = {
    enable = true;
    portals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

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
}
