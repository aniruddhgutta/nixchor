{
  config,
  lib,
  modules,
  stack,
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
  # the selection is a specialArg (see mkHost) so it can drive imports; options mirror it
  imports = [ modules.${stack.devices} ];

  options.stack = {
    devices = lib.mkOption {
      type = lib.types.enum [
        "udev"
        "mdevd" # wireplumber and iwd are a bit icky
        "gardendevd"
        "keventd" # doesn't finish booting... ever
      ];
      default = stack.devices;
      readOnly = true;
      description = "Device manager in use (set per host in flake.nix).";
    };

    session = lib.mkOption {
      type = lib.types.enum [
        "none"
        "elogind"
        "seatd"
        "sessiond" # wip, not supported
      ];
      default = stack.session;
      readOnly = true;
      description = "Session/seat manager in use (set per host in flake.nix).";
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

    # enable the selected device manager (only it is imported)
    services.${stack.devices}.enable = true;

    # set session implementation
    services.elogind.enable = cfg.session == "elogind";
    services.sessiond.enable = cfg.session == "sessiond";
    services.seatd.enable = cfg.session == "seatd";

    # libudev clients (wlroots, libinput) need hotplug events; mdevd rebroadcasts them
    providers.devices.forwardEvents = true;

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
  };
}
