{
  config,
  lib,
  pkgs,
  ...
}:

let
  # nix partition
  disk = "PARTUUID=966439a2-2851-49cb-9647-1194abf655ef";

  # btrfs subvolume helper
  subvol = vol: {
    device = disk;
    fsType = "btrfs";
    options = [ "subvol=${vol}" "noatime" ];
  };
in
{
  # mount filesystems
  fileSystems = {
    "/" = subvol "@";
    "/home" = subvol "@home";
    "/var/log" = subvol "@log";
    "/swap" = subvol "@swap";

    "/boot" = {
      device = "PARTUUID=623eea48-e325-4dc3-8f71-566008d62dde";
      fsType = "vfat";
      noCheck = true;
      options = [ "fmask=0022" "dmask=0022" ];
    };

    "/tmp" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [ "mode=1777" "nosuid" "nodev" "size=8G" ];
    };

    "/media/windows" = {
      device = "PARTUUID=3d14fb15-db9e-4ce6-9e4a-b598eeb35ef9";
      fsType = "ntfs3";
      options = [ "rw" "uid=1000" "gid=100" "nofail" ];
    };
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
