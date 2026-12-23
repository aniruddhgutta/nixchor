{
  modules,
  community,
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
    community.intel-lpmd
  ];

  # TODO: disable services from starting on boot (tailscale, bluetoothd)
  # enable services
  # services = {
  #   bluetooth.enable = true;
  #   tailscale.enable = true;
  #   intel-lpmd.enable = true;
  # };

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

  # autologin vye
  services.greetd.autologinUser = "vye";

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

  boot.kernelParams = [
    # use proper speaker layout
    "snd_sof_intel_hda_generic.hda_model=alc287-yoga9-bass-spk-pin"

    # enable hibernation
    "resume=PARTUUID=966439a2-2851-49cb-9647-1194abf655ef"
    "resume_offset=97106736"
  ];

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
