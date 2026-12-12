{
  config,
  lib,
  ...
}:

let
  cfg = config.stack;
in
{
  options.stack = {
    devices = lib.mkOption {
      type = lib.types.enum [
        "udev"
        "mdevd"
        "gardendevd"
        "keventd"
      ];
      default = "udev";
      description = "Device manager to use.";
    };

    session = lib.mkOption {
      type = lib.types.enum [
        "none"
        "elogind"
        "sessiond"
        "seatd"
      ];
      default = "elogind";
      description = "Session/seat manager to use.";
    };
  };

  config = {
    assertions = [
      {
        assertion = cfg.session == "elogind" -> cfg.devices == "udev";
        message = "elogind (stack.session = \"elogind\") requires the (e)udev device manager; set stack.devices = \"udev\"";
      }
    ];

    # set udev-implementation
    services.udev.enable = cfg.devices == "udev";
    services.mdevd.enable = cfg.devices == "mdevd";
    services.gardendevd.enable = cfg.devices == "gardendevd";
    services.keventd.enable = cfg.devices == "keventd";

    # set session implementation
    services.elogind.enable = cfg.session == "elogind";
    services.sessiond.enable = cfg.session == "sessiond";
    services.seatd.enable = cfg.session == "seatd";

    # required for graphical environments
    services.mdevd.nlgroups = lib.mkIf (cfg.devices == "mdevd") 4;
    users.users.vye.extraGroups = lib.mkIf (cfg.session == "seatd") [ "seatd" ];
  };
}
