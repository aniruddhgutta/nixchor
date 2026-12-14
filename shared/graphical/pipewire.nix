{
  config,
  modules,
  community,
  lib,
  pkgs,
  ...
}:

let
  pw = config.programs.pipewire;
  svc = command: { type.service.command = command; };

  # seatd related helpers
  seatd = config.stack.session == "seatd";
  seat = config.services.seatd.group;
in
{
  imports = [
    community.pipewire
    modules.rtkit
  ];

  # configure pipewire
  programs.pipewire = {
    enable = true;
    alsa.enable = true;
    jack.enable = true;

    # allow pipewire to use lsp-plugins for para-eqs
    extraLv2Packages = [
      (pkgs.lsp-plugins.override {
        buildVST3 = false;
        buildVST2 = false;
        buildCLAP = false;
        buildLADSPA = false;
        buildJACK = false;
        buildGStreamer = false;
      })
    ];

    # enable bluetooth enhancements via wireplumber
    wireplumber.extraConfig.bluetoothEnhancements = {
      "wireplumber.settings" = {
        "bluetooth.autoswitch-to-headset-profile" = false;
      };
      "monitor.bluez.properties" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.roles" = [ "a2dp_sink" "a2dp_source" ];
      };
    };
  };

  # pipewire uses rtkit to aquire realtime priority
  services = {
    rtkit.enable = true;
    rtkit.extraGroups = lib.optionals seatd [ seat ];
  };

  # start pipewire as a user service
  providers.services.users.vye.units = {
    pipewire = svc "${pw.package}/bin/pipewire";
    pipewire-pulse = svc "${pw.package}/bin/pipewire-pulse" // {
      requires = [ "pipewire" ];
    };
    wireplumber = svc "${pw.wireplumber.package}/bin/wireplumber" // {
      requires = [ "pipewire-pulse" ];
    };
  };
}
