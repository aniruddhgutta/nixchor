{
  config,
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = with modules; [
    dconf
    udisks2
    gvfs
  ];

  # install packages
  environment.systemPackages = with pkgs; [
    # thumbnails
    ffmpegthumbnailer
    libheif.out

    # file managers
    pcmanfm
    # nautilus
    # sushi
  ];

  # enable required services
  services = {
    gvfs.enable = true;
    udisks2.enable = true;
  };

  # enable dconf
  programs.dconf.enable = true;

  # fix udisks2.conf not existing
  services.udisks2.settings.udisks2.modules = lib.mkForce "*";
  environment.etc."udisks2/udisks2.conf".source =
    (pkgs.formats.ini { }).generate "udisks2.conf"
      config.services.udisks2.settings;
}
