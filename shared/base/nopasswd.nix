{
  config,
  lib,
  ...
}:

{
  # boilerplate for password-less commands
  options.nopasswd = lib.mkOption {
    type = with lib.types; listOf (nonEmptyListOf str);
    default = [ ];
  };

  config.providers.privileges.rules = map (cmd:
    {
      command = lib.head cmd;
      groups = [ "wheel" ];
      requirePassword = false;
    } // lib.optionalAttrs (lib.length cmd > 1) { args = lib.tail cmd; }
  ) config.nopasswd;
}
