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
    ./security.nix
    ./stack.nix
    ./tlp.nix
    ./users.nix
  ]
  # note: overlays are imported in nix.nix
  ++ (with modules; [
    autologin
    chronyd
    dinit
    fcron
    getty
    ntpdate
    tuigreet
  ]);

  # set timezone
  time.timeZone = lib.mkDefault "Asia/Kolkata";

  # use busybox for coreutils
  programs.coreutils.package = pkgs.busybox;

  # use dinit
  dinit = {
    enable = true;
    userSupervisor.enable = true;
  };

  # set cron implementation to fcron
  services.fcron.enable = true;

  # run ntpd at startup
  services.ntpdate.enable = true;

  # enable finit's getty
  services.getty.enable = true;
}
