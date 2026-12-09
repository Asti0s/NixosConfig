{
  flake.modules.nixos.tailscale-server = {
    config,
    net,
    ...
  }: {
    sops.secrets.TAILSCALE_AUTH_KEY = {};

    services.tailscale = {
      enable = true;
      useRoutingFeatures = "server";
      authKeyFile = config.sops.secrets.TAILSCALE_AUTH_KEY.path;
      extraUpFlags = [
        "--hostname=${net.hostname}"
        "--advertise-routes=${net.lanIp}/32"
      ];
    };
  };
}
