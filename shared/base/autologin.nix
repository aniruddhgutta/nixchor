{
  modules,
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [ modules.autologin ];

  services.autologin = lib.mkIf (!config.programs.tuigreet.enable) {
    enable = true;
    user = "vye";
    command = lib.mkDefault (
      pkgs.writeShellScript "autologin.sh" ''
        exec ${lib.getExe config.users.defaultUserShell} -l
      ''
    );
  };
}
