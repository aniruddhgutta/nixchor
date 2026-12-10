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
    ./tuigreet.nix
    ./xdg.nix
  ]
  ++ (with modules; [
    niri
    xwayland-satellite
    autologin
  ]);

  # enable niri with xwayland-satellite
  programs = {
    niri.enable = true;
    xwayland-satellite.enable = true;
  };

  # enable required services
  services.dbus.enable = true;

  # autolaunch niri if greetd is enabled
  services.greetd.settings.initial_session = lib.mkIf config.programs.tuigreet.enable {
    command = "${pkgs.dbus}/bin/dbus-run-session -- ${lib.getExe config.programs.niri.package} --session";
    user = "vye";
  };

  # autolaunch niri if tuigreet is disabled
  services.autologin.command = pkgs.writeShellScript "autologin.sh" ''
    exec ${pkgs.dbus}/bin/dbus-run-session -- ${lib.getExe config.programs.niri.package} --session
  '';

  # install required xdg-portals
  xdg.portal = {
    enable = true;
    portals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

  # use gtk file picker when nautilus isn't installed
  environment.etc = lib.mkIf (!lib.elem pkgs.nautilus config.environment.systemPackages) {
    "xdg/xdg-desktop-portal/niri-portals.conf".text = ''
      [preferred]
      default=gnome;gtk
      org.freedesktop.impl.portal.FileChooser=gtk
    '';
  };

  # fix swaylock authentication
  security.pam.services.swaylock.text = config.security.pam.services.login.text;
}
