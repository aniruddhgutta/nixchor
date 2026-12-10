{
  config,
  lib,
  pkgs,
  ...
}:

{
  # enable autologin
  services.autologin = lib.mkIf (!config.programs.tuigreet.enable) {
    enable = true;
    user = "vye";
    command = lib.mkDefault (
      pkgs.writeShellScript "autologin.sh" ''
        exec ${lib.getExe pkgs.yash} -l
      ''
    );
  };
}
