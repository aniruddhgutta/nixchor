{
  config,
  lib,
  pkgs,
  ...
}:

{
  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "thunderbolt"
    "nvme"
    "sdhci_pci"
  ];
  boot.initrd.kernelModules = lib.optionals (config.stack.devices == "mdevd") [
    "xe"
    "tun"
  ];
  boot.kernelModules = [  ];
  boot.extraModulePackages = [ ];
  boot.supportedFilesystems.ntfs3.enable = true;

  # for compatibility
  hardware.firmware = with pkgs; [
    linux-firmware
    sof-firmware
    wireless-regdb
  ];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-uuid/22ffdaac-0c73-4fc0-a156-1310775a4864";
      fsType = "btrfs";
      options = [ "subvol=@" ];
    };

    "/home" = {
      device = "/dev/disk/by-uuid/22ffdaac-0c73-4fc0-a156-1310775a4864";
      fsType = "btrfs";
      options = [ "subvol=@home" ];
    };

    "/var/log" = {
      device = "/dev/disk/by-uuid/22ffdaac-0c73-4fc0-a156-1310775a4864";
      fsType = "btrfs";
      options = [ "subvol=@log" ];
    };

    "/swap" = {
      device = "/dev/disk/by-uuid/22ffdaac-0c73-4fc0-a156-1310775a4864";
      fsType = "btrfs";
      options = [ "subvol=@swap" "noatime" ];
    };

    "/boot" = {
      device = "/dev/disk/by-uuid/E4DB-A40C";
      fsType = "vfat";
      noCheck = true;
      options = [ "fmask=0022" "dmask=0022" ];
    };

    "/media/windows" = {
      device = "/dev/disk/by-uuid/029AE0D39AE0C46F";
      fsType = "ntfs3";
      options = [ "rw" "uid=1000" "gid=100" "nofail" ];
    };
  };

  swapDevices = [ { device = "/swap/swapfile"; } ];
}
