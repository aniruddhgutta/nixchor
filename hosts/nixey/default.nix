{
  modules,
  config,
  lib,
  pkgs,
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

  # TODO: disable services from starting on boot (tailscale, bluetoothd)
  # enable services
  # services = {
  #   bluetooth.enable = true;
  #   tailscale.enable = true;
  # };

  # silent boot to desktop
  boot.kernelParams = [ "quiet" "loglevel=0" "vt.global_cursor_default=0" "console=tty12" ];
  providers.services.pid1.exec = lib.mkAfter [ "-q" ];  # dinit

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

  # add windows entry to limine
  programs.limine.extraEntries = lib.optionalString (config.fileSystems ? "/media/windows") ''
    /Windows 11
      protocol: efi_boot_entry
      entry: Windows Boot Manager
  '';

  # configure arc-igpu
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-compute-runtime
      vpl-gpu-rt
    ];
  };

  # workaround for intel be200 not waking up from sleep
  # ref: https://ratatoskr.run/linux-pci/2026/07/17301729/t
  providers.services.units.pci-quirks = {
    description = "be200-sleep-fix (replaces udev rules)";
    requires = config.providers.devices.lib.upTo "settled";
    type.oneshot.command = "${pkgs.writeShellScript "be200-sleep-fix" ''
      echo 0 > /sys/bus/pci/devices/0000:01:00.0/d3cold_allowed
    ''}";
  };
}
