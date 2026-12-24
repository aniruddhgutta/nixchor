{
  lib,
  modules,
  init,
  ...
}:

let
  # service managers that have a per-user supervisor
  userSup = [
    "dinit"
    "s6-rc"
    "runit"
    "systemd"
  ];
in
{
  # selection is a specialArg (see mkHost) so it can drive imports
  imports = [
    modules.${init.manager}
  ]
  ++ lib.optional (init.pid1 != "self") modules.${init.pid1};

  options.init = {
    manager = lib.mkOption {
      type = lib.types.enum [
        "dinit"
        "s6-rc"
        "runit"
        "openrc"
        "systemd"
        "perp" # needs pid1 = sinit/nxinit
        "harmonix-rc" # needs pid1 = sinit/nxinit
      ];
      default = init.manager;
      readOnly = true;
      description = "Service manager in use (set per host in flake.nix).";
    };

    pid1 = lib.mkOption {
      type = lib.types.enum [
        "self"
        "sinit"
        "nxinit"
      ];
      default = init.pid1;
      readOnly = true;
      description = "PID 1 in use; self means the service manager is PID 1.";
    };
  };

  config = lib.mkMerge [
    { ${init.manager}.enable = true; }
    (lib.optionalAttrs (init.pid1 != "self") { ${init.pid1}.enable = true; })
    (lib.optionalAttrs (builtins.elem init.manager userSup) {
      ${init.manager}.userSupervisor.enable = true;
    })
  ];
}
