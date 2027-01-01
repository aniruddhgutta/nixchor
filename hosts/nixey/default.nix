{
  modules,
  providers,
  lib,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./packages.nix
    ./kernel
  ] ++ (with modules; [
    zram-swap
    zzz
  ]);

  # silent boot to desktop
  boot.kernelParams = [ "quiet" "loglevel=0" "vt.global_cursor_default=0" "console=tty12" ];
  providers.services.pid1.exec = lib.mkAfter
    (lib.optionals (providers.services == "dinit") [ "-q" ]);

  # enable zzz
  programs.zzz.enable = true;
  providers.resumeAndSuspend.backend = "zzz";

  # password-less power-management
  nopasswd = [
    [ "poweroff" ] [ "reboot" ] [ "zzz" ] [ "ZZZ" ]
    [ "tee" "/sys/bus/platform/devices/VPC2004:00/conservation_mode" ]
  ];

  # enable zram-swap
  services.zram-swap = {
    enable = true;
    algorithm = "lz4";
  };

  # TODO: disable services from starting on boot (tailscale, bluetoothd)
  # enable services
  # services = {
  #   bluetooth.enable = true;
  #   tailscale.enable = true;
  # };
}
