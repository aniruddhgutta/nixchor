{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.river-classic;

  udevApi = config.providers.devices.libudev;

  libinput = pkgs.libinput.override (
    lib.optionalAttrs (udevApi != null) {
      udev = udevApi;
      wacomSupport = false;
    }
  );

  wlroots_0_20 = pkgs.wlroots_0_20.override {
    inherit libinput;
  };

  river-classic = pkgs.river-classic.override (
    lib.optionalAttrs (udevApi != null) {
      inherit libinput wlroots_0_20;
      udev = udevApi;
    }
  );

  exec = config.providers.services.user.sessionCommand {
    payload = [ (lib.getExe cfg.package) ];
    desktopNames = [ "river" ];
    sessionEnv = config.providers.services.user.waylandSessionEnv;
    log = "river";
  };

  sessionFile = pkgs.writeTextDir "share/wayland-sessions/${cfg.sessionName}.desktop" ''
    [Desktop Entry]
    Name=River Classic
    Comment=River Classic Wayland compositor
    DesktopNames=river
    Exec=${exec}
    Type=Application
  '';
in
{
  options.programs.river-classic = {
    enable = lib.mkEnableOption "river-classic Wayland compositor";

    package = lib.mkOption {
      type = lib.types.package;
      default = river-classic;
      defaultText = lib.literalExpression "pkgs.river-classic";
      description = "The river-classic package to use.";
    };

    sessionName = lib.mkOption {
      type = lib.types.str;
      default = "river";
      description = "Filename, without .desktop, for the display-manager session.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      cfg.package
      (lib.hiPrio sessionFile)
    ];
  };
}
