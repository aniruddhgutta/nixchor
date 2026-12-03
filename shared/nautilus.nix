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

  # install packages
  environment.systemPackages = with pkgs; [
    nautilus
    # sushi
    ffmpegthumbnailer
    libheif.out
  ];

  # enable required services
  services = {
    gvfs.enable = true;
    udisks2.enable = true;
  };

  # fix udisks2.conf not existing
  services.udisks2.settings.udisks2.modules = lib.mkForce "*";
  environment.etc."udisks2/udisks2.conf".source =
    (pkgs.formats.ini { }).generate "udisks2.conf"
      config.services.udisks2.settings;
}
