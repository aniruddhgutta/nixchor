{
  modules,
  community,
  config,
  lib,
  ...
}:

{
  imports = with modules; [
    iwd
    bluetooth
  ];

  # bringup loopback device
  providers.services.units.loopback = {
    description = "loopback";
    type.oneshot.command = "${config.programs.coreutils.package}/bin/ip link set lo up";
  };

  # enable iwd
  services.iwd = {
    enable = true;
    settings.General = {
      # randomise mac-id
      AddressRandomization = "network";
      AddressRandomizationRange = "full";
    };
  };
  programs.resolvconf.enable = true;

  # configure bluetooth
  services.bluetooth = {
    enable = lib.mkDefault false;
    settings.General = {
      Enable = "Source,Sink,Media,Socket";
      Experimental = true;
    };
  };
}
