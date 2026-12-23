{
  fileSystems = {
    "/" = {
      device = "PARTUUID=966439a2-2851-49cb-9647-1194abf655ef";
      fsType = "btrfs";
      options = [ "subvol=@" ];
    };

    "/home" = {
      device = "PARTUUID=966439a2-2851-49cb-9647-1194abf655ef";
      fsType = "btrfs";
      options = [ "subvol=@home" ];
    };

    "/var/log" = {
      device = "PARTUUID=966439a2-2851-49cb-9647-1194abf655ef";
      fsType = "btrfs";
      options = [ "subvol=@log" ];
    };

    "/swap" = {
      device = "PARTUUID=966439a2-2851-49cb-9647-1194abf655ef";
      fsType = "btrfs";
      options = [ "subvol=@swap" "noatime" ];
    };

    "/boot" = {
      device = "PARTUUID=623eea48-e325-4dc3-8f71-566008d62dde";
      fsType = "vfat";
      noCheck = true;
      options = [ "fmask=0022" "dmask=0022" ];
    };

    "/media/windows" = {
      device = "PARTUUID=3d14fb15-db9e-4ce6-9e4a-b598eeb35ef9";
      fsType = "ntfs3";
      options = [ "rw" "uid=1000" "gid=100" "nofail" ];
    };
  };

  swapDevices = [ { device = "/swap/swapfile"; } ];
}
