{
  config,
  lib,
  ...
}:

let
  cfg = config.stack;

  # seatd related helpers
  seatd = cfg.session == "seatd";
  seat = config.services.seatd.group;
  nopass = cmd: {
    command = cmd;
    groups = [ seat ];
    requirePassword = false;
  };
in
{
  options.stack = {
    devices = lib.mkOption {
      type = lib.types.enum [
        "udev"
        "mdevd"
        "gardendevd"
        "keventd" # doesn't finish booting... ever
      ];
      default = "udev";
      description = "Device manager to use.";
    };

    session = lib.mkOption {
      type = lib.types.enum [
        "none"
        "elogind"
        "seatd"
        "sessiond" # wip, not supported
      ];
      default = "elogind";
      description = "Session/seat manager to use.";
    };
  };

  config = {
    # force eudev when elogind is selected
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

    # handle cases which require logind:
    # add extra groups due to a lack of uaccess acls
    users.users.vye.extraGroups = lib.optionals seatd [
      seat
      "audio"
      "video"
      "input"
    ];

    # allow no-password usage for few commands
    providers.privileges.rules = lib.optionals seatd [
      (nopass "poweroff")
      (nopass "reboot")
    ];

    # fix iwd race condition
    finit.services.iwd.conditions = lib.optionals seatd "service/dbus/ready";
  };
}
