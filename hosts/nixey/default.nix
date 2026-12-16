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

  # disable tuigreet
  programs.tuigreet.enable = false;

  # minimal stack
  stack = {
    devices = "gardendevd";
    session = "seatd";
  };

  # add windows entry to limine
  programs.limine.extraEntries = lib.optionalString (config.fileSystems ? "/media/windows") ''
    /Windows 11
      protocol: efi_boot_entry
      entry: Windows Boot Manager
  '';

  # configure intel hardware
  hardware = {
    # enable microcode upates
    cpu.intel.updateMicrocode = true;

    # arc-igpu
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
        intel-compute-runtime
        vpl-gpu-rt
      ];
    };
  };

  # use proper speaker layout
  programs.modprobe.extraConfig = ''
    options snd-sof-intel-hda-generic hda_model=alc287-yoga9-bass-spk-pin
  '';

  boot = {
    # use 6.12-lts kernel to fix freezes
    # ref: https://gist.github.com/Blizzke/9bfc3efd835dd607df39cee9cdd7205c
    kernelPackages = pkgs.linuxPackages_6_12;

    kernelParams = [
      # force xe driver
      "i915.force_probe=!7d51"
      "xe.force_probe=7d51"

      # enable psr
      "xe.enable_psr=1"

      # enable hibernation
      "resume=PARTUUID=966439a2-2851-49cb-9647-1194abf655ef"
      "resume_offset=97106736"
    ];
  };

  providers.services.units.pci-quirks = {
    description = "pci quirks (replaces udev rules)";
    requires = [ "devices-settled" ];
    type.oneshot.command = "${pkgs.writeShellScript "pci-quirks" ''
      # drop the unused O2 Micro SD reader (57:00.0):
      # sdhci-pci keeps it and root port 1c.0 in D0 even with no card,
      # which blocks deep package c-states
      echo 1 > /sys/bus/pci/devices/0000:57:00.0/remove

      # workaround for intel be200 not waking up from sleep
      # ref: https://ratatoskr.run/linux-pci/2026/07/17301729/t
      echo 0 > /sys/bus/pci/devices/0000:01:00.0/d3cold_allowed
    ''}";
  };

  # (for testing various freeze-related solutions)
  # programs.modprobe.blacklist = [ "iwlwifi" ];
  # environment.systemPackages = with pkgs; [
  #   linuxKernel.packages.linux_6_12.turbostat
  #   pciutils
  #   perf
  #   psmisc
  # ];
}
