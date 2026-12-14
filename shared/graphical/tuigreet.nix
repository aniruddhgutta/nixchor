{
  lib,
  modules,
  ...
}:

{
  imports = [ modules.tuigreet ];

  # configure tuigreet
  programs.tuigreet = {
    enable = lib.mkDefault true;
    extraArgs = [
      "-t" "-r"
      "--theme" "border=magenta;text=cyan;prompt=cyan;time=blue;action=blue;button=yellow;container=black;input=green"
    ];
  };

  # needed for tuigreet to work
  # finit.runlevel = 3;
}
