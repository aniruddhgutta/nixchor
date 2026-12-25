{
  modules,
  lib,
  pkgs,
  ...
}:

{
  imports = [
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

  # enable agetty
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

  # run ntpd at startup
  services.ntpdate.enable = true;

  # enable sysklogd
  services.sysklogd.enable = true;

  # reboot/poweroff without password
  providers.privileges.rules = map (m: {
    command = "initctl";
    args = [ m ];
    groups = [ "wheel" ];
    requirePassword = false;
  }) [ "poweroff" "reboot" "halt" ];
}
