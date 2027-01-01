{
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./backlight.nix
    ./kernel.nix
    ./limine.nix
    ./man.nix
    ./networking.nix
    ./nix.nix
    ./nopasswd.nix
    ./packages.nix
    ./security.nix
    ./providers.nix
    ./tailscale.nix
    ./tlp.nix
    ./users.nix
  ]
  # note: overlays are imported in nix.nix
  ++ (with modules; [
    getty
    mdevd
    ntpdate
    sysklogd
  ]);

  # set timezone
  time.timeZone = lib.mkDefault "Asia/Kolkata";

  # use busybox for coreutils
  programs.coreutils.package = pkgs.busybox;

  # enable agetty with autologin
  services.getty = {
    enable = true;
    ttys = [ "tty1" "tty2" "tty3" "tty4" ];
    autologinUser = "vye";
    extraArgs = [ "--noissue" "--skip-login" "--nonewline" ];
    args = { device, login, autologin, extraArgs }:
      [ "--login-program" login ]
      ++ lib.optionals (autologin != null) [ "--autologin" autologin ]
      ++ extraArgs
      ++ [ device "linux" ];
  };

  # enable mdevd
  services.mdevd.enable = true;
  providers.devices.forwardEvents = true;

  # run ntpd at startup
  services.ntpdate.enable = true;

  # enable sysklogd
  services.sysklogd.enable = true;

  # disable shellcheck
  programs.sh.check = false;

  # reboot/poweroff without password
  nopasswd = map (m: [ "initctl" m ]) [ "poweroff" "reboot" "halt" ];
}
