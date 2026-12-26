{
  modules,
  community,
  config,
  lib,
  ...
}:

let
  cfg = config.services.tailscale;
in
{
  imports = [
    modules.nftables
    community.tailscale
  ];

  # configure tailscale
  services.tailscale = {
    enable = lib.mkDefault false;
    authKeyFile = "/etc/tailscale-key";
    extraUpFlags = [ "--ssh" ];
    extraDaemonFlags = [ "--no-logs-no-support" ];
  };

  # allow tailnet peers to reach any port on this machine
  services.nftables = {
    enable = cfg.enable;
    trustedInterfaces = lib.optionals cfg.enable [ cfg.interfaceName ];
  };
  providers.firewall.allowedUDPPorts = lib.optionals cfg.enable [ cfg.port ];
}
