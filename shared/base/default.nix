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
    ./init.nix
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
    getty
    ntpdate
    sysklogd
  ]);

  # set timezone
  time.timeZone = lib.mkDefault "Asia/Kolkata";

  # use busybox for coreutils
  programs.coreutils.package = pkgs.busybox;

  # enable finit's getty
  services.getty.enable = true;

  # run ntpd at startup
  services.ntpdate.enable = true;

  # enable sysklogd
  services.sysklogd.enable = true;
}
