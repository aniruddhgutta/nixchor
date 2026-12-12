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

  # seatd related helpers
  seatd = config.stack.session == "seatd";
  seat = config.services.seatd.group;
in
{
  imports = [
    ../dinit.nix

    # finix modules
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

  # start pipewire as a user service (when dinit is enabled)
  dinit.user.services = lib.optionalAttrs config.dinit.enable {
    pipewire = {
      type = "process";
      command = "${pw.package}/bin/pipewire";
      restart = true;
      log-type = "buffer";
    };

    pipewire-pulse = {
      type = "process";
      command = "${pw.package}/bin/pipewire-pulse";
      prepared-by = [ "pipewire" ];
      restart = true;
    };

    # ref: https://github.com/finix-community/community-modules/blob/main/modules/programs/pipewire/README.md#usage
    wireplumber-delay = {
      type = "scripted";
      command = "${config.programs.coreutils.package}/bin/sleep 0.5";
      depends-on = [ "pipewire-pulse" ];
    };

    wireplumber = {
      type = "process";
      command = "${pw.wireplumber.package}/bin/wireplumber";
      prepared-by = [ "wireplumber-delay" ];
      restart = true;
    };
  };
}
