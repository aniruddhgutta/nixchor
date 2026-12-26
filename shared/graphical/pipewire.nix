{
  config,
  community,
  pkgs,
  ...
}:

let
  pw = config.programs.pipewire;
  svc = command: { type.service.command = command; };
in
{
  imports = [ community.pipewire ];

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
