{
  config,
  lib,
  modules,
  pkgs,
  ...
}:

let
  sessions = "/run/current-system/sw/share/wayland-sessions";
  cfg = config.services.greetd;
in
{
  imports = [ modules.tuigreet ];

  options.services.greetd.autologinUser = lib.mkOption {
    type = with lib.types; nullOr str;
    default = null;
    description = ''
      Log this user straight into the one installed wayland session at boot. With none or
      several installed it falls through to the greeter.
    '';
  };

  config = {
    programs.tuigreet = {
      enable = lib.mkDefault true;
      extraArgs = [
        "-t" "-r" "--remember-session"
        "--sessions" sessions
        "--theme" "border=magenta;text=cyan;prompt=cyan;time=blue;action=blue;button=yellow;container=black;input=green"
      ];
    };

    services.greetd.settings.initial_session = lib.mkIf (cfg.autologinUser != null) {
      user = cfg.autologinUser;
      command = "${pkgs.writeShellScript "autologin" ''
        set -- ${sessions}/*.desktop
        [ -e "$1" ] && [ $# -eq 1 ] || exit 1
        set -f
        exec $(${lib.getExe pkgs.gnused} -n 's/^Exec=//p' "$1")
      ''}";
    };
  };
}
