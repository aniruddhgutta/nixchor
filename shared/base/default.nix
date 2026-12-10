{
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./autologin.nix
    ./backlight.nix
    ./kernel.nix
    ./limine.nix
    ./man.nix
    ./networking.nix
    ./nix.nix
    ./packages.nix
    ./stack.nix
    ./tlp.nix
    ./security.nix
    ./users.nix
  ]
  # note: overlays are imported in nix.nix
  ++ (with modules; [
    autologin
    chronyd
    fcron
    getty
    tuigreet
  ]);

  # set timezone
  time.timeZone = lib.mkDefault "Asia/Kolkata";

  # use busybox for coreutils
  programs.coreutils.package = pkgs.busybox;

  # set cron implementation to fcron
  services.fcron.enable = true;

  # enable chrony (timesync)
  services.chrony.enable = true;

  # enable finit's getty
  services.getty.enable = true;

  # TEMP: until this fix gets merged upstream -
  # https://github.com/finit-project/finit/commit/94bdccd2002d8847736743cb31e9b7bd56bdcada
  finit.tmpfiles.rules = lib.mkAfter [
    "d /tmp 1777 root root -"
  ];
}
