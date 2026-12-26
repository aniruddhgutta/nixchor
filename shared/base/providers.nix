{
  lib,
  modules,
  providers,
  ...
}:

let
  inherit (providers) services init;
  hosted = init != "self";
in
{
  imports = [ modules.${services} ] ++ lib.optional hosted modules.${init};

  init = {
    ${services} = {
      enable = true;
      userSupervisor.enable = true;
    };
  }
  // lib.optionalAttrs hosted { ${init}.enable = true; };
}
