{
  modules,
  providers,
  lib,
  ...
}:

let
  nopass = cmd: {
    command = cmd;
    groups = [ "wheel" ];
    requirePassword = false;
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./packages.nix
    ./kernel

    modules.zzz
  ];

  # silent boot to desktop
  boot.kernelParams = [ "quiet" "loglevel=0" "vt.global_cursor_default=0" "console=tty12" ];
  providers.services.pid1.exec = lib.mkAfter
    (lib.optionals (providers.services == "dinit") [ "-q" ]);

  # enable zzz
  programs.zzz.enable = true;
  providers = {
    resumeAndSuspend.backend = "zzz";
    privileges.rules = [
      # use zzz without a password
      (nopass "zzz")
      (nopass "ZZZ")

      # change conservation mode without a password
      ((nopass "tee") // {
        args = [ "/sys/bus/platform/devices/VPC2004:00/conservation_mode" ];
      })
    ];
  };

  # TODO: disable services from starting on boot (tailscale, bluetoothd)
  # enable services
  # services = {
  #   bluetooth.enable = true;
  #   tailscale.enable = true;
  # };
}
