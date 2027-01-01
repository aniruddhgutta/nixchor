{
  config,
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = with modules; [
    udisks2
    gvfs
  ];

  # install thumbnailers and aft
  environment.systemPackages = with pkgs; [
    ffmpegthumbnailer
    libheif.out
    android-file-transfer
  ];

  # enable gvfs and udisks2
  services = {
    gvfs.enable = true;
    udisks2.enable = true;
  };

  # add hotplug rule for aft
  services.mdevd.hotplugRules = lib.mkBefore ''
    SUBSYSTEM=usb;DEVTYPE=usb_device;.* root:users 0660
  '';

  # fix udisks2.conf not existing
  services.udisks2.settings.udisks2.modules = lib.mkForce "*";
  environment.etc."udisks2/udisks2.conf".source =
    (pkgs.formats.ini { }).generate "udisks2.conf"
      config.services.udisks2.settings;
}
